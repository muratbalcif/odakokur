import { Injectable } from '@nestjs/common';
import { Db, PrismaService } from '../../database/prisma.service';
import { LearnersService, levelOf } from '../learners/learners.service';
import { comprehension, wordsPerMinute } from '../reading/scoring';
import { addDays, dayOf, streak, ZONE } from './days';


export class DayDto {
  /** Türkiye saatine göre gün, ör. 2026-12-15 */
  day: string;
  activeMs: number;
  readings: number;
  exercises: number;
}

export class WeekDto {
  /** Haftanın pazartesisi */
  weekStart: string;
  activeMs: number;
  activeDays: number;
  readings: number;
  exercises: number;
}

export class ReadingPointDto {
  contentId: string;
  title: string;
  /** Farklı düzeylerin hızları birbiriyle karşılaştırılmaz */
  level: number;
  completedAt: Date;
  /** 6–8 yaşta ve gerçekçi olmayan sürede null */
  wpm: number | null;
  comprehension: number;
}

export class OverviewDto {
  todayMs: number;
  goalMs: number;
  weekMs: number;
  totalMs: number;
  readings: number;
  exercises: number;
  streakDays: number;
  /** Güncel düzeydeki son ilk okuma */
  lastReading: ReadingPointDto | null;
}

@Injectable()
export class ProgressService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
  ) {}

  /** Çalışılan günler, eskiden yeniye. */
  days(learnerId: string, db: Db = this.db): Promise<DayDto[]> {
    return db.$queryRaw<DayDto[]>`
      SELECT to_char("completedAt" AT TIME ZONE ${ZONE}, 'YYYY-MM-DD') AS "day",
             SUM("activeMs")::float8 AS "activeMs", SUM("r")::int AS "readings", SUM(1 - "r")::int AS "exercises"
      FROM (SELECT "completedAt", "activeMs", 1 AS "r" FROM "reading_sessions" WHERE "learnerId" = ${learnerId}::uuid
            UNION ALL SELECT "completedAt", "activeMs", 0 FROM "exercise_sessions" WHERE "learnerId" = ${learnerId}::uuid) s
      GROUP BY 1 ORDER BY 1`;
  }

  async daily(userId: string, learnerId: string): Promise<DayDto[]> {
    await this.learners.requireOwned(userId, learnerId);
    const byDay = new Map((await this.days(learnerId)).map((d) => [d.day, d]));
    const today = dayOf(new Date());
    return Array.from({ length: 30 }, (_, i) => addDays(today, i - 29)).map((day) => byDay.get(day) ?? { day, activeMs: 0, readings: 0, exercises: 0 });
  }

  async weekly(userId: string, learnerId: string): Promise<WeekDto[]> {
    await this.learners.requireOwned(userId, learnerId);
    const days = await this.days(learnerId);
    const thisWeek = monday(dayOf(new Date()));
    return Array.from({ length: 12 }, (_, i) => addDays(thisWeek, (i - 11) * 7)).map((weekStart) => {
      const own = days.filter((d) => monday(d.day) === weekStart);
      const sum = (k: 'activeMs' | 'readings' | 'exercises') => own.reduce((s, d) => s + d[k], 0);
      return { weekStart, activeMs: sum('activeMs'), activeDays: own.length, readings: sum('readings'), exercises: sum('exercises') };
    });
  }

  /** Her metnin yalnızca ilk okunuşu ölçümdür. */
  async reading(userId: string, learnerId: string): Promise<ReadingPointDto[]> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const rows = await this.db.$queryRaw<{ contentId: string; title: string; level: number; completedAt: Date; activeMs: number; wordCount: number; correct: number; total: number }[]>`
      SELECT * FROM (
        SELECT DISTINCT ON (v."contentId") v."contentId", v."title", c."level", s."completedAt", s."activeMs", v."wordCount",
               s."comprehensionCorrect" AS "correct", s."comprehensionTotal" AS "total"
        FROM "reading_sessions" s JOIN "content_versions" v ON v."id" = s."contentVersionId" JOIN "contents" c ON c."id" = v."contentId"
        WHERE s."learnerId" = ${learnerId}::uuid
        ORDER BY v."contentId", s."completedAt", s."id") f
      ORDER BY "completedAt"`;
    return rows.map((r) => ({
      contentId: r.contentId, title: r.title, level: r.level, completedAt: r.completedAt,
      wpm: l.ageBand === 'AGE_6_8' ? null : wordsPerMinute(r.wordCount, r.activeMs),
      comprehension: comprehension(r.correct, r.total),
    }));
  }

  async overview(userId: string, learnerId: string): Promise<OverviewDto> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const [days, points] = await Promise.all([this.days(learnerId), this.reading(userId, learnerId)]);
    const today = dayOf(new Date());
    const sum = (list: DayDto[], k: 'activeMs' | 'readings' | 'exercises') => list.reduce((s, d) => s + d[k], 0);
    return {
      todayMs: sum(days.filter((d) => d.day === today), 'activeMs'),
      goalMs: l.goalMinutes * 60_000,
      weekMs: sum(days.filter((d) => monday(d.day) === monday(today)), 'activeMs'),
      totalMs: sum(days, 'activeMs'),
      readings: sum(days, 'readings'),
      exercises: sum(days, 'exercises'),
      streakDays: streak(new Set(days.map((d) => d.day)), today),
      lastReading: points.filter((p) => p.level === levelOf(l.ageBand)).at(-1) ?? null,
    };
  }
}

const monday = (day: string) => addDays(day, -((new Date(`${day}T00:00:00Z`).getUTCDay() + 6) % 7));
