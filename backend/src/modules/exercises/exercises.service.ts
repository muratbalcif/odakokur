import { Injectable } from '@nestjs/common';
import { ApiProperty } from '@nestjs/swagger';
import { Prisma } from '@prisma/client';
import { IsInt, IsOptional, IsUUID, Max, Min, ValidateIf } from 'class-validator';
import { AppError } from '../../common/errors';
import { Page, paging } from '../../common/http';
import { checkTimes, sameTimes, SessionInput, SessionQuery } from '../../common/session';
import { isUniqueViolation, PrismaService } from '../../database/prisma.service';
import { ContentService } from '../content/content.service';
import { LearnersService } from '../learners/learners.service';
import { ExerciseRules, exerciseStars } from './rules';


export class CreateExerciseSessionDto extends SessionInput {
  @IsUUID()
  exerciseId: string;

  @IsInt() @Min(1) @Max(1_000_000)
  exerciseVersion: number;

  /** Oynanan aşama; aşamasız egzersizde ve haritadaki harf durağında boş */
  @IsOptional() @IsInt() @Min(1) @Max(100)
  stage?: number;

  /** Metne bağlı egzersizlerde zorunlu */
  @IsOptional() @IsUUID()
  contentId?: string;

  @ValidateIf((o: CreateExerciseSessionDto) => !!o.contentId) @IsInt() @Min(1) @Max(1_000_000)
  contentVersion?: number;

  @IsInt() @Min(0) @Max(10_000)
  errors: number;
}

export class RulesDto implements ExerciseRules {
  maxStage: number | null;
  /** [3 yıldız için en çok hata, 2 yıldız için en çok hata] */
  @ApiProperty({ type: 'array', items: { type: 'integer' }, nullable: true })
  starErrors: [number, number] | null;
  @ApiProperty({ enum: ['required', 'optional', 'none'] })
  content: ExerciseRules['content'];
}

export class ExerciseDto {
  id: string;
  code: string;
  category: string;
  title: string;
  version: number;
  rules: RulesDto;
}

export class ExerciseSessionDto {
  id: string;
  learnerId: string;
  exerciseCode: string;
  exerciseVersion: number;
  contentId: string | null;
  contentVersion: number | null;
  stage: number | null;
  errors: number;
  activeMs: number;
  startedAt: Date;
  completedAt: Date;
  stars: number | null;
}

const include = { exerciseVersion: { include: { exercise: true } }, contentVersion: true } as const;

type Row = Prisma.ExerciseSessionGetPayload<{ include: typeof include }>;

const rulesOf = (v: { rules: Prisma.JsonValue }) => v.rules as unknown as ExerciseRules;

const view = (s: Row): ExerciseSessionDto => ({
  id: s.id,
  learnerId: s.learnerId,
  exerciseCode: s.exerciseVersion.exercise.code,
  exerciseVersion: s.exerciseVersion.version,
  contentId: s.contentVersion?.contentId ?? null,
  contentVersion: s.contentVersion?.version ?? null,
  stage: s.stage,
  errors: s.errors,
  activeMs: s.activeMs,
  startedAt: s.startedAt,
  completedAt: s.completedAt,
  stars: exerciseStars(rulesOf(s.exerciseVersion), s.errors),
});

@Injectable()
export class ExercisesService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
    private readonly content: ContentService,
  ) {}

  async list(id?: string): Promise<ExerciseDto[]> {
    const rows = await this.db.exercise.findMany({ where: { id }, orderBy: { code: 'asc' }, include: { versions: { orderBy: { version: 'desc' }, take: 1 } } });
    return rows.map(({ versions: [v], ...e }) => ({ ...e, version: v.version, rules: rulesOf(v) }));
  }

  async create(userId: string, key: string, d: CreateExerciseSessionDto) {
    checkTimes(d);
    const { learnerId, stage, errors, startedAt, completedAt, activeMs } = d;
    try {
      const row = await this.db.$transaction(async (tx) => {
        await this.learners.requireWritable(tx, userId, learnerId);
        const v = await tx.exerciseVersion.findUnique({ where: { exerciseId_version: { exerciseId: d.exerciseId, version: d.exerciseVersion } } });
        if (!v) throw new AppError('NOT_FOUND', ['Egzersiz bulunamadı']);
        const rules = rulesOf(v);
        if (rules.content === 'required' ? !d.contentId : rules.content === 'none' && d.contentId) throw new AppError('INVALID_REQUEST', ['contentId bu egzersizin kurallarına uymuyor']);
        // Metinle oynanan harf durağının aşaması yoktur; serbest oyunda aşama gerekir.
        const staged = rules.maxStage !== null && !d.contentId;
        if (staged ? !stage || stage > rules.maxStage! : stage != null) throw new AppError('INVALID_REQUEST', ['stage bu egzersizin kurallarına uymuyor']);
        const text = d.contentId ? await this.content.version(d.contentId, d.contentVersion, tx) : null;
        return tx.exerciseSession.create({
          data: { learnerId, idempotencyKey: key, exerciseVersionId: v.id, contentVersionId: text?.id, stage, errors, startedAt, completedAt, activeMs },
          include,
        });
      });
      return view(row);
    } catch (e) {
      if (!isUniqueViolation(e)) throw e;
      await this.learners.requireOwned(userId, learnerId);
      const old = await this.db.exerciseSession.findUniqueOrThrow({ where: { learnerId_idempotencyKey: { learnerId, idempotencyKey: key } }, include });
      const same =
        old.exerciseVersion.exerciseId === d.exerciseId && old.exerciseVersion.version === d.exerciseVersion && old.stage === (stage ?? null) && old.errors === errors &&
        (old.contentVersion?.contentId ?? null) === (d.contentId ?? null) && (!d.contentId || old.contentVersion?.version === d.contentVersion) && sameTimes(old, d);
      if (!same) throw new AppError('IDEMPOTENCY_CONFLICT');
      return view(old);
    }
  }

  async sessions(userId: string, q: SessionQuery) {
    await this.learners.requireOwned(userId, q.learnerId);
    const where = { learnerId: q.learnerId };
    const [rows, total] = await this.db.$transaction([
      this.db.exerciseSession.findMany({ where, include, orderBy: [{ completedAt: 'desc' }, { id: 'desc' }], ...paging(q) }),
      this.db.exerciseSession.count({ where }),
    ]);
    return new Page(rows.map(view), { page: q.page, limit: q.limit, total });
  }
}
