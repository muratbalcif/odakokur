import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../database/prisma.service';
import { ExerciseRules, exerciseStars } from '../exercises/rules';
import { LearnersService, levelOf } from '../learners/learners.service';
import { readingStars } from '../reading/scoring';


const STOPS = ['READING', 'WORD_HUNT', 'ORDERING', 'LETTER_FIND'] as const;

export class StopDto {
  code: string;
  /** En iyi sonuç; tamamlanmadıysa 0 */
  stars: number;
}

export class RegionDto {
  region: number;
  contentId: string;
  title: string;
  unlocked: boolean;
  completed: boolean;
  stops: StopDto[];
}

export class StageDto {
  code: string;
  /** Oynanacak aşama */
  stage: number;
  maxStage: number;
}

export class SummaryDto {
  stars: number;
  maxStars: number;
  regions: RegionDto[];
  stages: StageDto[];
}

export class BadgeDto {
  code: string;
  title: string;
  earned: boolean;
}

/**
 * Ödüller saklanmaz, doğrulanmış oturumlardan hesaplanır. Bu yüzden aynı ödül iki kez verilemez
 * ve ayrı bir "ödül al" ucuna gerek yoktur.
 */
@Injectable()
export class GamificationService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
  ) {}

  async summary(userId: string, learnerId: string): Promise<SummaryDto> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const [contents, readings, games, exercises] = await Promise.all([
      this.db.content.findMany({
        where: { level: levelOf(l.ageBand), region: { not: null }, versions: { some: { publishedAt: { not: null } } } },
        orderBy: { region: 'asc' },
        include: { versions: { where: { publishedAt: { not: null } }, orderBy: { version: 'desc' }, take: 1, select: { title: true } } },
      }),
      this.db.readingSession.findMany({ where: { learnerId }, select: { comprehensionCorrect: true, comprehensionTotal: true, contentVersion: { select: { contentId: true } } } }),
      this.db.exerciseSession.findMany({
        where: { learnerId },
        select: { stage: true, errors: true, contentVersion: { select: { contentId: true } }, exerciseVersion: { select: { rules: true, exercise: { select: { code: true } } } } },
      }),
      this.db.exercise.findMany({ orderBy: { code: 'asc' }, include: { versions: { orderBy: { version: 'desc' }, take: 1 } } }),
    ]);

    const best = new Map<string, number>();
    const add = (contentId: string, stop: string, stars: number | null) => {
      const k = `${contentId}/${stop}`;
      best.set(k, Math.max(best.get(k) ?? 0, stars ?? 0));
    };
    for (const r of readings) add(r.contentVersion.contentId, 'READING', readingStars(r.comprehensionCorrect, r.comprehensionTotal));
    for (const g of games) if (g.contentVersion) add(g.contentVersion.contentId, g.exerciseVersion.exercise.code, exerciseStars(rules(g.exerciseVersion.rules), g.errors));

    let previousDone = true;
    const regions = contents.map((c): RegionDto => {
      const stops = STOPS.map((code) => ({ code, stars: best.get(`${c.id}/${code}`) ?? 0 }));
      const completed = stops.every((s) => s.stars > 0);
      // Metni antrenmanda okunan bölge de açılır; uygulamadaki kuralın aynısı.
      const unlocked = previousDone || stops[0].stars > 0;
      previousDone = completed;
      return { region: c.region!, contentId: c.id, title: c.versions[0].title, unlocked, completed, stops };
    });
    const stages = exercises.flatMap((e) => {
      const max = rules(e.versions[0].rules).maxStage;
      if (max === null) return [];
      const played = games.filter((g) => g.exerciseVersion.exercise.code === e.code).map((g) => g.stage ?? 0);
      return [{ code: e.code, stage: Math.min(Math.max(0, ...played) + 1, max), maxStage: max }];
    });
    return {
      stars: regions.flatMap((r) => r.stops).reduce((s, x) => s + x.stars, 0),
      maxStars: regions.length * STOPS.length * 3,
      regions,
      stages,
    };
  }

  async badges(userId: string, learnerId: string): Promise<BadgeDto[]> {
    const s = await this.summary(userId, learnerId);
    const readings = await this.db.readingSession.count({ where: { learnerId } });
    const done = s.regions.filter((r) => r.completed).length;
    return [
      { code: 'FIRST_READING', title: 'İlk okuma', earned: readings > 0 },
      { code: 'FIRST_REGION', title: 'İlk bölge tamam', earned: done > 0 },
      { code: 'ALL_REGIONS', title: 'Bütün dünya tamam', earned: done > 0 && done === s.regions.length },
      { code: 'TOP_STAGE', title: 'Bir oyunda son aşama', earned: s.stages.some((g) => g.stage === g.maxStage) },
    ];
  }
}

const rules = (j: unknown) => j as ExerciseRules;
