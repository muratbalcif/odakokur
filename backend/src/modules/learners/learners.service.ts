import { Injectable } from '@nestjs/common';
import { AgeBand, Learner, Prisma } from '@prisma/client';
import { AppError } from '../../common/errors';
import { CONSENT_VERSION } from '../../config/config';
import { Db, isUniqueViolation, PrismaService } from '../../database/prisma.service';
import { AuditService } from '../audit/audit.service';
import type { ConsentDto, CreateLearnerDto, LearnerDto, UpdateLearnerDto } from './learners.dto';

export const levelOf = (b: AgeBand) => ({ AGE_6_8: 1, AGE_9_12: 2, AGE_13_17: 3, AGE_18_PLUS: 3 })[b];
const consentActive = (l: Learner) => l.profileType === 'SELF' || l.consentVersion === CONSENT_VERSION;

export const learnerView = (l: Learner): LearnerDto => ({
  id: l.id,
  profileType: l.profileType,
  nickname: l.nickname,
  ageBand: l.ageBand,
  avatar: l.avatar,
  goalMinutes: l.goalMinutes,
  readingLevel: levelOf(l.ageBand),
  consentActive: consentActive(l),
});

@Injectable()
export class LearnersService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  /** Profil erişiminin tek kapısı. Olmayan ve başkasına ait profil aynı yanıtı alır. */
  async requireOwned(userId: string, id: string, db: Db = this.db): Promise<Learner> {
    const l = await db.learner.findFirst({ where: { id, ownerUserId: userId } });
    if (!l) throw new AppError('FORBIDDEN');
    return l;
  }

  /** Çalışma kaydı yazmadan önce: sahiplik, onay ve onayın bu sırada geri çekilmesine karşı kilit. */
  async requireWritable(tx: Db, userId: string, id: string): Promise<Learner> {
    await tx.$queryRaw`SELECT 1 FROM "learners" WHERE "id" = ${id}::uuid FOR SHARE`;
    const l = await this.requireOwned(userId, id, tx);
    if (!consentActive(l)) throw new AppError('CONSENT_REQUIRED');
    return l;
  }

  async create(userId: string, d: CreateLearnerDto) {
    const { consentVersion, ...data } = d;
    this.checkAge(d.profileType, d.ageBand);
    const child = d.profileType === 'CHILD';
    if (child && !consentVersion) throw new AppError('CONSENT_REQUIRED');
    if (child && consentVersion !== CONSENT_VERSION) throw new AppError('CONSENT_VERSION_OUTDATED');
    try {
      const l = await this.db.$transaction(async (tx) => {
        const l = await tx.learner.create({ data: { ...data, ownerUserId: userId, consentVersion: child ? CONSENT_VERSION : null } });
        await this.audit.record(tx, 'learner.created', userId, l.id);
        if (child) {
          await tx.consent.create({ data: { learnerId: l.id, userId, textVersion: CONSENT_VERSION, action: 'GRANTED' } });
          await this.audit.record(tx, 'consent.granted', userId, l.id);
        }
        return l;
      });
      return learnerView(l);
    } catch (e) {
      if (!isUniqueViolation(e)) throw e;
      const existing = await this.db.learner.findUnique({ where: { id: d.id } });
      if (!existing) throw new AppError('SELF_PROFILE_EXISTS');
      return learnerView(await this.requireOwned(userId, d.id));
    }
  }

  async list(userId: string) {
    return (await this.db.learner.findMany({ where: { ownerUserId: userId }, orderBy: { createdAt: 'asc' } })).map(learnerView);
  }

  async update(userId: string, id: string, d: UpdateLearnerDto) {
    return this.db.$transaction(async (tx) => {
      const l = await this.requireOwned(userId, id, tx);
      if (d.ageBand) this.checkAge(l.profileType, d.ageBand);
      const updated = await tx.learner.update({ where: { id }, data: { ...d } });
      await this.audit.record(tx, 'learner.updated', userId, id);
      return learnerView(updated);
    });
  }

  async remove(userId: string, id: string) {
    await this.db.$transaction(async (tx) => {
      const { count } = await tx.learner.deleteMany({ where: { id, ownerUserId: userId } });
      if (!count) throw new AppError('FORBIDDEN');
      await this.audit.record(tx, 'learner.deleted', userId, id);
    });
  }

  async consent(userId: string, id: string, d: ConsentDto) {
    return this.db.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT 1 FROM "learners" WHERE "id" = ${id}::uuid FOR UPDATE`;
      const l = await this.requireOwned(userId, id, tx);
      const grant = d.action === 'GRANTED';
      if (l.profileType === 'SELF') throw new AppError('INVALID_REQUEST', ['Yetişkin profilinde veli onayı yoktur']);
      if (grant && d.textVersion !== CONSENT_VERSION) throw new AppError('CONSENT_VERSION_OUTDATED');
      if (grant && consentActive(l)) return learnerView(l);
      const data: Prisma.LearnerUpdateInput = { consentVersion: grant ? CONSENT_VERSION : null };
      const updated = await tx.learner.update({ where: { id }, data });
      await tx.consent.create({ data: { learnerId: id, userId, textVersion: grant ? CONSENT_VERSION : (l.consentVersion ?? d.textVersion), action: d.action } });
      if (!grant) {
        await tx.readingSession.deleteMany({ where: { learnerId: id } });
        await tx.exerciseSession.deleteMany({ where: { learnerId: id } });
        await tx.learningProfile.deleteMany({ where: { learnerId: id } });
        await tx.learningPlan.deleteMany({ where: { learnerId: id } });
        await tx.learningDecision.deleteMany({ where: { learnerId: id } });
      }
      await this.audit.record(tx, grant ? 'consent.granted' : 'consent.withdrawn', userId, id);
      return learnerView(updated);
    });
  }

  private checkAge(type: string, band: AgeBand) {
    if ((type === 'SELF') !== (band === 'AGE_18_PLUS')) {
      throw new AppError('INVALID_REQUEST', ['SELF profili yalnızca AGE_18_PLUS, CHILD profili 18 yaş altı olabilir']);
    }
  }
}
