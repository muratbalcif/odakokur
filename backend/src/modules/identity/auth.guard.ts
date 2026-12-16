import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import { AppError } from '../../common/errors';
import { AuthRequest, IS_PUBLIC } from '../../common/http';
import { PrismaService } from '../../database/prisma.service';

/** Her uç varsayılan olarak giriş ister; açık uçlar `@Public()` taşır. */
@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly jwt: JwtService,
    private readonly db: PrismaService,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(c: ExecutionContext) {
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, [c.getHandler(), c.getClass()])) return true;
    const req = c.switchToHttp().getRequest<AuthRequest>();
    const [scheme, token] = (req.headers.authorization ?? '').split(' ');
    if (scheme !== 'Bearer' || !token) throw new AppError('UNAUTHENTICATED');
    let p: { sub: string; sessionId: string; type: string };
    try {
      p = await this.jwt.verifyAsync(token, { algorithms: ['HS256'] });
    } catch {
      throw new AppError('UNAUTHENTICATED');
    }
    if (p.type !== 'access') throw new AppError('UNAUTHENTICATED');
    // Kapatılan oturum ve silinen hesap, belirtecin süresi dolmadan da erişemez.
    const s = await this.db.authSession.findUnique({ where: { id: p.sessionId }, select: { userId: true, authenticatedAt: true } });
    if (!s || s.userId !== p.sub) throw new AppError('UNAUTHENTICATED');
    req.auth = { userId: p.sub, sessionId: p.sessionId, authenticatedAt: s.authenticatedAt };
    return true;
  }
}
