import { Type } from 'class-transformer';
import { IsDate, IsInt, IsUUID, Max, Min } from 'class-validator';
import { AppError } from './errors';
import { PageQuery } from './http';

export class SessionInput {
  @IsUUID()
  learnerId: string;

  @Type(() => Date) @IsDate()
  startedAt: Date;

  @Type(() => Date) @IsDate()
  completedAt: Date;

  /** Duraklama ve arka plan hariç süre */
  @IsInt() @Min(1) @Max(4 * 3600_000)
  activeMs: number;
}
export class LearnerQuery {
  @IsUUID()
  learnerId: string;
}
export class SessionQuery extends PageQuery {
  @IsUUID()
  learnerId: string;
}

/** Cihaz saati biraz kayabilir; imkânsız kayıtlar reddedilir. */
export function checkTimes({ startedAt, completedAt, activeMs }: SessionInput) {
  if (completedAt < startedAt || activeMs > completedAt.getTime() - startedAt.getTime() + 1000) {
    throw new AppError('INVALID_REQUEST', ['activeMs, startedAt ile completedAt arasına sığmalı']);
  }
  if (completedAt.getTime() > Date.now() + 86400_000) throw new AppError('INVALID_REQUEST', ['completedAt gelecekte olamaz']);
}
/** Aynı anahtarla gelen kayıt gerçekten aynı mı? */
export const sameTimes = (a: Omit<SessionInput, 'learnerId'>, b: Omit<SessionInput, 'learnerId'>) =>
  a.activeMs === b.activeMs && a.startedAt.getTime() === b.startedAt.getTime() && a.completedAt.getTime() === b.completedAt.getTime();
