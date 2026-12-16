import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { EmailCodeKind, User } from '@prisma/client';
import * as argon2 from 'argon2';
import { createHash, createHmac, randomBytes, randomInt, timingSafeEqual } from 'crypto';
import { AppError } from '../../common/errors';
import type { Auth } from '../../common/http';
import { config } from '../../config/config';
import { Db, isUniqueViolation, PrismaService } from '../../database/prisma.service';
import { AuditService } from '../audit/audit.service';
import type { LoginDto, RegisterDto, ResetPasswordDto, TokensDto, VerifyEmailDto } from './identity.dto';
import { MailService } from './mail.service';
import { Provider, SocialService } from './social.service';

const ACCESS_SEC = 15 * 60;
const REFRESH_MS = 60 * 86400_000;
const GRACE_MS = 30_000;
const CODE_MS = 10 * 60_000;
const CODE_ATTEMPTS = 5;
const REAUTH_MS = 10 * 60_000;

const sha = (s: string) => createHash('sha256').update(s).digest('hex');
const same = (a: string, b: string | null) => b !== null && a.length === b.length && timingSafeEqual(Buffer.from(a), Buffer.from(b));
/** Altı haneli kod tek başına tahmin edilebilir; özeti sunucu sırrına bağlanır. */
const codeHash = (userId: string, kind: EmailCodeKind, code: string) => createHmac('sha256', config.jwtSecret).update(`${kind}:${userId}:${code}`).digest('hex');
const hashPassword = (p: string) => argon2.hash(p, { type: argon2.argon2id });

/** Hassas işlemler son 10 dakikada gerçek giriş ister. */
export function requireRecentLogin(auth: Auth) {
  if (Date.now() - auth.authenticatedAt.getTime() > REAUTH_MS) throw new AppError('REAUTH_REQUIRED');
}

@Injectable()
export class IdentityService {
  /** Kayıtsız e-postada da aynı süre harcansın diye. */
  private readonly dummyHash = hashPassword(randomBytes(16).toString('hex'));

  constructor(
    private readonly db: PrismaService,
    private readonly jwt: JwtService,
    private readonly mail: MailService,
    private readonly social: SocialService,
    private readonly audit: AuditService,
  ) {}

  async register(d: RegisterDto) {
    const passwordHash = await hashPassword(d.password);
    let user: User;
    try {
      user = await this.db.$transaction(async (tx) => {
        const u = await tx.user.create({ data: { email: d.email, passwordHash, firstName: d.firstName, lastName: d.lastName } });
        await this.audit.record(tx, 'user.registered', u.id);
        return u;
      });
    } catch (e) {
      throw isUniqueViolation(e) ? new AppError('EMAIL_TAKEN') : e;
    }
    await this.sendCode(user, 'VERIFY');
  }

  async resendVerification(email: string) {
    const user = await this.db.user.findUnique({ where: { email } });
    if (user && !user.emailVerifiedAt) await this.sendCode(user, 'VERIFY');
  }

  async verifyEmail(d: VerifyEmailDto): Promise<TokensDto> {
    const user = await this.useCode(d.email, 'VERIFY', d.code);
    return this.db.$transaction(async (tx) => {
      await tx.user.update({ where: { id: user.id }, data: { emailVerifiedAt: new Date() } });
      return this.openSession(tx, user.id, d.deviceName);
    });
  }

  async login(d: LoginDto): Promise<TokensDto> {
    const user = await this.db.user.findUnique({ where: { email: d.email } });
    const ok = await argon2.verify(user?.passwordHash ?? (await this.dummyHash), d.password);
    if (!user?.passwordHash || !ok) throw new AppError('INVALID_CREDENTIALS');
    if (!user.emailVerifiedAt) throw new AppError('EMAIL_NOT_VERIFIED');
    return this.db.$transaction((tx) => this.openSession(tx, user.id, d.deviceName));
  }

  async socialLogin(provider: Provider, token: string, nonce?: string, deviceName?: string): Promise<TokensDto> {
    const { subject, email } = await this.social.verify(provider, token, nonce);
    try {
      return await this.db.$transaction(async (tx) => {
        const linked = await tx.authAccount.findUnique({ where: { provider_subject: { provider, subject } } });
        if (linked) return this.openSession(tx, linked.userId, deviceName);
        // Aynı e-postalı hesaba kendiliğinden bağlanmaz: o hesabı başkası açmış olabilir.
        const user = await tx.user.create({ data: { email, emailVerifiedAt: new Date(), accounts: { create: { provider, subject } } } });
        await this.audit.record(tx, 'user.registered', user.id);
        return this.openSession(tx, user.id, deviceName);
      });
    } catch (e) {
      throw isUniqueViolation(e) ? new AppError('ACCOUNT_EXISTS') : e;
    }
  }

  async forgotPassword(email: string) {
    const user = await this.db.user.findUnique({ where: { email } });
    if (user) await this.sendCode(user, 'RESET');
  }

  async resetPassword(d: ResetPasswordDto) {
    const user = await this.useCode(d.email, 'RESET', d.code);
    const passwordHash = await hashPassword(d.newPassword);
    await this.db.$transaction(async (tx) => {
      // Kod e-postaya gittiği için adres de doğrulanmış olur.
      await tx.user.update({ where: { id: user.id }, data: { passwordHash, emailVerifiedAt: user.emailVerifiedAt ?? new Date() } });
      await tx.authSession.deleteMany({ where: { userId: user.id } });
      await this.audit.record(tx, 'user.password_reset', user.id);
    });
  }

  async changePassword(auth: Auth, current: string, next: string) {
    const user = await this.db.user.findUniqueOrThrow({ where: { id: auth.userId } });
    if (!user.passwordHash || !(await argon2.verify(user.passwordHash, current))) throw new AppError('INVALID_CREDENTIALS');
    const passwordHash = await hashPassword(next);
    await this.db.$transaction(async (tx) => {
      await tx.user.update({ where: { id: user.id }, data: { passwordHash } });
      await tx.authSession.deleteMany({ where: { userId: user.id, id: { not: auth.sessionId } } });
      await this.audit.record(tx, 'user.password_changed', user.id);
    });
  }

  async refresh(token: string): Promise<TokensDto> {
    const [id, secret] = token.split('.');
    if (!secret || !/^[0-9a-f-]{36}$/.test(id)) throw new AppError('UNAUTHENTICATED');
    const session = await this.db.authSession.findUnique({ where: { id } });
    if (!session || session.expiresAt < new Date()) throw new AppError('UNAUTHENTICATED');
    const presented = sha(secret);
    const current = same(presented, session.refreshHash);
    // Yanıtı yolda kaybolan cihaz eski belirteçle kısa süre yeniden deneyebilir.
    const retry = same(presented, session.previousHash) && Date.now() - session.rotatedAt!.getTime() < GRACE_MS;
    if (!current && !retry) return this.reused(session.userId, id);

    const next = randomBytes(32).toString('base64url');
    const now = new Date();
    const { count } = await this.db.authSession.updateMany({
      where: { id, refreshHash: session.refreshHash },
      data: {
        refreshHash: sha(next),
        lastUsedAt: now,
        expiresAt: new Date(now.getTime() + REFRESH_MS),
        ...(current && { previousHash: presented, rotatedAt: now }),
      },
    });
    // Eşzamanlı yenilemede ilk gelen kazanır; diğeri yeniden dener.
    return count ? this.tokens(session.userId, id, next) : this.refresh(token);
  }

  private async reused(userId: string, id: string): Promise<never> {
    await this.db.$transaction(async (tx) => {
      await tx.authSession.deleteMany({ where: { id } });
      await this.audit.record(tx, 'user.refresh_reuse', userId, id);
    });
    throw new AppError('UNAUTHENTICATED');
  }

  sessions(auth: Auth) {
    return this.db.authSession
      .findMany({ where: { userId: auth.userId, expiresAt: { gt: new Date() } }, orderBy: { lastUsedAt: 'desc' }, select: { id: true, deviceName: true, lastUsedAt: true } })
      .then((l) => l.map((s) => ({ ...s, current: s.id === auth.sessionId })));
  }

  async closeSession(auth: Auth, id: string) {
    await this.db.$transaction(async (tx) => {
      const { count } = await tx.authSession.deleteMany({ where: { id, userId: auth.userId } });
      if (!count) throw new AppError('NOT_FOUND');
      await this.audit.record(tx, id === auth.sessionId ? 'user.logout' : 'user.session_revoked', auth.userId, id);
    });
  }

  private async openSession(tx: Db, userId: string, deviceName?: string): Promise<TokensDto> {
    const secret = randomBytes(32).toString('base64url');
    await tx.authSession.deleteMany({ where: { userId, expiresAt: { lt: new Date() } } });
    const s = await tx.authSession.create({ data: { userId, deviceName, refreshHash: sha(secret), expiresAt: new Date(Date.now() + REFRESH_MS) } });
    await this.audit.record(tx, 'user.login', userId, s.id);
    return this.tokens(userId, s.id, secret);
  }

  private tokens(userId: string, sessionId: string, secret: string): TokensDto {
    return {
      accessToken: this.jwt.sign({ sub: userId, sessionId, type: 'access' }, { expiresIn: ACCESS_SEC }),
      refreshToken: `${sessionId}.${secret}`,
      expiresInSec: ACCESS_SEC,
    };
  }

  private async sendCode(user: User, kind: EmailCodeKind) {
    const code = randomInt(1_000_000).toString().padStart(6, '0');
    const data = { codeHash: codeHash(user.id, kind, code), attempts: 0, expiresAt: new Date(Date.now() + CODE_MS) };
    await this.db.emailCode.upsert({ where: { userId_kind: { userId: user.id, kind } }, create: { userId: user.id, kind, ...data }, update: data });
    this.mail.send(user.email, kind === 'VERIFY' ? 'OdakOkur doğrulama kodu' : 'OdakOkur şifre sıfırlama kodu', `Kodunuz: ${code}\nKod 10 dakika geçerlidir. Bu isteği siz yapmadıysanız bu iletiyi yok sayın.`);
  }

  private async useCode(email: string, kind: EmailCodeKind, code: string): Promise<User> {
    const user = await this.db.user.findUnique({ where: { email } });
    if (!user) throw new AppError('INVALID_CODE');
    const where = { userId: user.id, kind };
    // Deneme, kod karşılaştırılmadan önce sayılır; paralel istekler sınırı aşamaz.
    const { count } = await this.db.emailCode.updateMany({ where: { ...where, attempts: { lt: CODE_ATTEMPTS }, expiresAt: { gt: new Date() } }, data: { attempts: { increment: 1 } } });
    if (!count) throw new AppError('INVALID_CODE');
    const used = await this.db.emailCode.deleteMany({ where: { ...where, codeHash: codeHash(user.id, kind, code) } });
    if (!used.count) throw new AppError('INVALID_CODE');
    return user;
  }
}
