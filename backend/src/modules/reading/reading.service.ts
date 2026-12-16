import { Injectable } from '@nestjs/common';
import { AgeBand, Prisma } from '@prisma/client';
import { ArrayMaxSize, IsArray, IsInt, IsUUID, Max, Min } from 'class-validator';
import { isDeepStrictEqual } from 'util';
import { AppError } from '../../common/errors';
import { Page, paging } from '../../common/http';
import { checkTimes, sameTimes, SessionInput, SessionQuery } from '../../common/session';
import { isUniqueViolation, PrismaService } from '../../database/prisma.service';
import { ContentService } from '../content/content.service';
import { LearnersService } from '../learners/learners.service';
import { comprehension, readingStars, wordsPerMinute } from './scoring';


export class CreateReadingDto extends SessionInput {
  @IsUUID()
  contentId: string;

  @IsInt() @Min(1) @Max(1_000_000)
  contentVersion: number;

  /** Seçilen şıkların sırası, soru sırasıyla. Doğru sayısını sunucu hesaplar */
  @IsArray() @ArrayMaxSize(50) @IsInt({ each: true }) @Min(0, { each: true }) @Max(20, { each: true })
  answers: number[];
}

export class ReadingDto {
  id: string;
  learnerId: string;
  contentId: string;
  contentVersion: number;
  title: string;
  level: number;
  startedAt: Date;
  completedAt: Date;
  activeMs: number;
  wordCount: number;
  /** 6–8 yaşta ve gerçekçi olmayan sürede null */
  wpm: number | null;
  comprehensionCorrect: number;
  comprehensionTotal: number;
  comprehension: number;
  stars: number;
  /** Metnin ilk okunuşu değilse true; gelişim grafiğine girmez */
  repeat: boolean;
}

const include = { contentVersion: { include: { content: true } } } as const;

type Row = Prisma.ReadingSessionGetPayload<{ include: typeof include }>;

@Injectable()
export class ReadingService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
    private readonly content: ContentService,
  ) {}

  async create(userId: string, key: string, d: CreateReadingDto): Promise<ReadingDto> {
    checkTimes(d);
    const { learnerId, contentId, contentVersion, answers, startedAt, completedAt, activeMs } = d;
    try {
      const [row, band] = await this.db.$transaction(async (tx) => {
        const learner = await this.learners.requireWritable(tx, userId, learnerId);
        const v = await this.content.version(contentId, contentVersion, tx);
        if (answers.length !== v.questions.length || answers.some((a, i) => a >= v.questions[i].options.length)) {
          throw new AppError('INVALID_REQUEST', ['answers, metnin sorularıyla eşleşmiyor']);
        }
        const row = await tx.readingSession.create({
          data: {
            learnerId, idempotencyKey: key, contentVersionId: v.id, startedAt, completedAt, activeMs, answers,
            comprehensionCorrect: answers.filter((a, i) => a === v.questions[i].answer).length,
            comprehensionTotal: answers.length,
          },
          include,
        });
        return [row, learner.ageBand] as const;
      });
      return (await this.views([row], band))[0];
    } catch (e) {
      if (!isUniqueViolation(e)) throw e;
      const learner = await this.learners.requireOwned(userId, learnerId);
      const old = await this.db.readingSession.findUniqueOrThrow({ where: { learnerId_idempotencyKey: { learnerId, idempotencyKey: key } }, include });
      const same = old.contentVersion.contentId === contentId && old.contentVersion.version === contentVersion && isDeepStrictEqual(old.answers, answers) && sameTimes(old, d);
      if (!same) throw new AppError('IDEMPOTENCY_CONFLICT');
      return (await this.views([old], learner.ageBand))[0];
    }
  }

  async list(userId: string, q: SessionQuery) {
    const learner = await this.learners.requireOwned(userId, q.learnerId);
    const where = { learnerId: q.learnerId };
    const [rows, total] = await this.db.$transaction([
      this.db.readingSession.findMany({ where, include, orderBy: [{ completedAt: 'desc' }, { id: 'desc' }], ...paging(q) }),
      this.db.readingSession.count({ where }),
    ]);
    return new Page(await this.views(rows, learner.ageBand), { page: q.page, limit: q.limit, total });
  }

  async get(userId: string, id: string) {
    const row = await this.db.readingSession.findFirst({ where: { id, learner: { ownerUserId: userId } }, include: { ...include, learner: true } });
    if (!row) throw new AppError('FORBIDDEN');
    return (await this.views([row], row.learner.ageBand))[0];
  }

  /** İlk okuma kayıt sırasına göre değil okuma zamanına göre bulunur: çevrimdışı kayıtlar geç gelebilir. */
  private async views(rows: Row[], band: AgeBand): Promise<ReadingDto[]> {
    if (!rows.length) return [];
    const first = await this.db.$queryRaw<{ id: string }[]>`
      SELECT DISTINCT ON (v."contentId") s."id"
      FROM "reading_sessions" s JOIN "content_versions" v ON v."id" = s."contentVersionId"
      WHERE s."learnerId" = ${rows[0].learnerId}::uuid
      ORDER BY v."contentId", s."completedAt", s."id"`;
    const firsts = new Set(first.map((f) => f.id));
    return rows.map((s) => {
      const { content, wordCount, version, title } = s.contentVersion;
      const [correct, total] = [s.comprehensionCorrect, s.comprehensionTotal];
      return {
        id: s.id, learnerId: s.learnerId, contentId: content.id, contentVersion: version, title, level: content.level,
        startedAt: s.startedAt, completedAt: s.completedAt, activeMs: s.activeMs, wordCount,
        wpm: band === 'AGE_6_8' ? null : wordsPerMinute(wordCount, s.activeMs),
        comprehensionCorrect: correct, comprehensionTotal: total, comprehension: comprehension(correct, total), stars: readingStars(correct, total),
        repeat: !firsts.has(s.id),
      };
    });
  }
}
