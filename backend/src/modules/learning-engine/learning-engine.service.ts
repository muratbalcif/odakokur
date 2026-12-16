import { Injectable } from '@nestjs/common';
import { Learner, LearningProfile, Prisma } from '@prisma/client';
import { Page, PageQuery, paging } from '../../common/http';
import { Db, PrismaService } from '../../database/prisma.service';
import { ExerciseRules, exerciseStars } from '../exercises/rules';
import { LearnersService, levelOf } from '../learners/learners.service';
import { addDays, dayOf } from '../progress/days';
import { ProgressService } from '../progress/progress.service';
import { comprehension, wordsPerMinute } from '../reading/scoring';
import type { DecisionDto, LearningPlanDto, LearningProfileDto, PlannedDayDto, RecommendationsDto } from './learning-engine.dto';
import { plan } from './planner';
import { evaluate, levelChange, stageFor } from './rules';
import { ruleset } from './ruleset';
import type { EngineInput, Evaluation, Hit, Metrics, Task } from './types';

/** Saklanan sonuç; sütun Json olduğu için biçimi burada tanımlıdır. */
interface Result {
  metrics: Metrics;
  hits: Hit[];
}
const json = (v: unknown) => v as Prisma.InputJsonValue;
const published = { some: { publishedAt: { not: null } } } as const;

@Injectable()
export class LearningEngineService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
    private readonly progress: ProgressService,
  ) {}

  async profile(userId: string, learnerId: string): Promise<LearningProfileDto | null> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const p = await this.db.learningProfile.findUnique({ where: { learnerId } });
    return p && this.profileView(l, p);
  }

  evaluate(userId: string, learnerId: string): Promise<LearningProfileDto> {
    return this.locked(userId, learnerId, async (tx, l) => this.profileView(l, (await this.run(tx, l)).profile));
  }

  /** Günün planı bir kez oluşur; gün içinde yeniden istenirse aynısı döner. */
  generate(userId: string, learnerId: string): Promise<LearningPlanDto> {
    return this.locked(userId, learnerId, async (tx, l) => {
      const day = dayOf(new Date());
      const existing = await tx.learningPlan.findUnique({ where: { learnerId_day: { learnerId, day } } });
      if (!existing) {
        const { input, evaluation, hits } = await this.run(tx, l);
        const [tasks] = plan(input, evaluation, 1, ruleset);
        await tx.learningPlan.create({
          data: {
            learnerId, day, rulesetVersion: ruleset.version, tasks: json(tasks), messages: hits.map((h) => h.message),
            targetMinutes: tasks.reduce((s, t) => s + t.minutes, 0),
          },
        });
        await tx.learningDecision.createMany({ data: tasks.flatMap((t) => this.selectionDecisions(learnerId, t, input, evaluation)) });
      }
      return (await this.todayView(tx, learnerId))!;
    });
  }

  async plan(userId: string, learnerId: string) {
    await this.learners.requireOwned(userId, learnerId);
    return this.todayView(this.db, learnerId);
  }

  /** Bugünden başlayan yedi gün; bugünden sonrası öngörüdür ve saklanmaz. */
  async week(userId: string, learnerId: string): Promise<PlannedDayDto[]> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const input = await this.load(this.db, l);
    const stored = await this.db.learningPlan.findUnique({ where: { learnerId_day: { learnerId, day: input.today } } });
    const days = plan(input, evaluate(input, ruleset), 7, ruleset, stored ? (stored.tasks as unknown as Task[]) : undefined);
    return days.map((tasks, n) => ({ day: addDays(input.today, n), minutes: tasks.reduce((s, t) => s + t.minutes, 0), tasks }));
  }

  async recommendations(userId: string, learnerId: string): Promise<RecommendationsDto | null> {
    const p = await this.plan(userId, learnerId);
    return p && { next: p.tasks.find((t) => !t.done) ?? null, messages: p.messages };
  }

  async decisions(userId: string, learnerId: string, q: PageQuery): Promise<Page<DecisionDto>> {
    await this.learners.requireOwned(userId, learnerId);
    const where = { learnerId };
    const [rows, total] = await this.db.$transaction([
      this.db.learningDecision.findMany({ where, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }], omit: { learnerId: true }, ...paging(q) }),
      this.db.learningDecision.count({ where }),
    ]);
    return new Page(rows, { page: q.page, limit: q.limit, total });
  }

  /** Aynı profilin iki değerlendirmesi sırayla yapılır; onay bu sırada geri çekilemez. */
  private locked<T>(userId: string, learnerId: string, work: (tx: Db, l: Learner) => Promise<T>) {
    return this.db.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT 1 FROM "learners" WHERE "id" = ${learnerId}::uuid AND "ownerUserId" = ${userId}::uuid FOR UPDATE`;
      return work(tx, await this.learners.requireWritable(tx, userId, learnerId));
    });
  }

  /** Değerlendirir, gerekiyorsa metin düzeyini değiştirir ve yalnızca yeni çalışan kuralları geçmişe yazar. */
  private async run(tx: Db, l: Learner) {
    const learnerId = l.id;
    const previous = await tx.learningProfile.findUnique({ where: { learnerId } });
    let input = await this.load(tx, l, previous);
    let evaluation = evaluate(input, ruleset);
    const now = new Date();
    const decisions: Prisma.LearningDecisionCreateManyInput[] = [];
    const change = levelChange(input, evaluation.metrics, ruleset);
    if (change) {
      const from = evaluation.metrics;
      input = { ...input, levelOffset: change.levelOffset, levelChangedAt: now };
      evaluation = evaluate(input, ruleset);
      decisions.push({
        learnerId, type: 'LEVEL_CHANGE', selected: `LEVEL_${evaluation.metrics.level}`, reason: change.reason, ruleCode: change.code, ruleVersion: ruleset.version,
        input: json({ from: from.level, comprehension: from.comprehension }),
      });
    }
    const old = previous?.rulesetVersion === ruleset.version ? (previous.result as unknown as Result).hits.map((h) => h.code) : [];
    for (const h of evaluation.hits) {
      if (!old.includes(h.code)) decisions.push({ learnerId, type: 'RULE', reason: h.reason, ruleCode: h.code, ruleVersion: ruleset.version, input: json(evaluation.metrics) });
    }
    if (decisions.length) await tx.learningDecision.createMany({ data: decisions });
    const hits: Hit[] = change ? [{ code: change.code, area: change.area, reason: change.reason, message: change.message }, ...evaluation.hits] : evaluation.hits;
    const data = {
      levelOffset: input.levelOffset, levelChangedAt: input.levelChangedAt, rulesetVersion: ruleset.version, evaluatedAt: now,
      result: json({ metrics: evaluation.metrics, hits } satisfies Result),
    };
    const profile = await tx.learningProfile.upsert({ where: { learnerId }, create: { learnerId, ...data }, update: data });
    return { input, evaluation, hits, profile };
  }

  private selectionDecisions(learnerId: string, t: Task, input: EngineInput, e: Evaluation): Prisma.LearningDecisionCreateManyInput[] {
    const common = { learnerId, type: 'EXERCISE_SELECTION', selected: t.exerciseCode ?? 'READING', ruleVersion: ruleset.version };
    const selection = { ...common, reason: t.reason, ruleCode: t.ruleCode, input: json({ area: t.area, weight: e.weights[t.area], contentId: t.contentId, minutes: t.minutes, targetWpm: t.targetWpm }) };
    if (t.stage === null) return [selection];
    const s = stageFor(input, t.exerciseCode!, input.exercises.find((x) => x.code === t.exerciseCode)!.maxStage ?? 1, ruleset);
    return [selection, { ...common, selected: `${t.exerciseCode}/${s.stage}`, reason: s.reason, ruleCode: s.ruleCode, input: json({ stage: s.stage }) }];
  }

  private async load(db: Db, l: Learner, profile?: LearningProfile | null): Promise<EngineInput> {
    const learnerId = l.id;
    const order = [{ completedAt: 'asc' as const }, { id: 'asc' as const }];
    const [p, readings, games, days, contents, exercises] = await Promise.all([
      profile === undefined ? db.learningProfile.findUnique({ where: { learnerId } }) : profile,
      db.readingSession.findMany({
        where: { learnerId }, orderBy: order,
        select: { completedAt: true, activeMs: true, comprehensionCorrect: true, comprehensionTotal: true, contentVersion: { select: { contentId: true, wordCount: true, content: { select: { level: true } } } } },
      }),
      // shortcut: son 500 oyun seçim ve aşama için yeter; sıklık çok artarsa kod başına son kayıtlar sorgulanmalı.
      db.exerciseSession
        .findMany({
          where: { learnerId }, orderBy: [{ completedAt: 'desc' }, { id: 'desc' }], take: 500,
          select: { completedAt: true, stage: true, errors: true, contentVersion: { select: { contentId: true } }, exerciseVersion: { select: { rules: true, exercise: { select: { code: true, category: true } } } } },
        })
        .then((g) => g.reverse()),
      this.progress.days(learnerId, db),
      db.content.findMany({
        where: { versions: published }, orderBy: [{ level: 'asc' }, { region: { sort: 'asc', nulls: 'last' } }, { slug: 'asc' }],
        select: { id: true, level: true, region: true, versions: { where: { publishedAt: { not: null } }, orderBy: { version: 'desc' }, take: 1, select: { title: true, wordCount: true } } },
      }),
      db.exercise.findMany({ orderBy: { code: 'asc' }, include: { versions: { orderBy: { version: 'desc' }, take: 1 } } }),
    ]);
    const seen = new Set<string>();
    return {
      ageBand: l.ageBand,
      goalMinutes: l.goalMinutes,
      today: dayOf(new Date()),
      ageLevel: levelOf(l.ageBand),
      levelOffset: p?.levelOffset ?? 0,
      levelChangedAt: p?.levelChangedAt ?? null,
      readings: readings.map((s) => {
        const { contentId, wordCount, content } = s.contentVersion;
        const first = !seen.has(contentId);
        seen.add(contentId);
        return {
          contentId, first, level: content.level, at: s.completedAt, comprehension: comprehension(s.comprehensionCorrect, s.comprehensionTotal),
          wpm: l.ageBand === 'AGE_6_8' ? null : wordsPerMinute(wordCount, s.activeMs),
        };
      }),
      games: games.map((g) => ({
        ...g.exerciseVersion.exercise, contentId: g.contentVersion?.contentId ?? null, stage: g.stage, at: g.completedAt,
        stars: exerciseStars(g.exerciseVersion.rules as unknown as ExerciseRules, g.errors),
      })),
      days,
      contents: contents.map(({ versions: [v], ...c }) => ({ ...c, title: v.title, minutes: Math.ceil(v.wordCount / 100) })),
      exercises: exercises.map((e) => ({ code: e.code, category: e.category, maxStage: (e.versions[0].rules as unknown as ExerciseRules).maxStage })),
    };
  }

  private profileView(l: Learner, p: LearningProfile): LearningProfileDto {
    const { metrics, hits } = p.result as unknown as Result;
    const by = (s: string) => (['comprehension', 'attention', 'memory'] as const).filter((k) => metrics[k].status === s).map((k) => k.toUpperCase());
    return {
      ...metrics, strengths: by('HIGH'), focusAreas: by('LOW'), messages: hits.map((h) => h.message),
      dailyGoalMinutes: l.goalMinutes, weeklyGoalMinutes: l.goalMinutes * ruleset.consistency.weeklyDays,
      rulesetVersion: p.rulesetVersion, evaluatedAt: p.evaluatedAt,
    };
  }

  private async todayView(db: Db, learnerId: string): Promise<LearningPlanDto | null> {
    const day = dayOf(new Date());
    const p = await db.learningPlan.findUnique({ where: { learnerId_day: { learnerId, day } } });
    if (!p) return null;
    const since = { learnerId, completedAt: { gte: new Date(`${day}T00:00:00+03:00`) } };
    const contentVersion = { select: { contentId: true } };
    const [reads, games] = await Promise.all([
      db.readingSession.findMany({ where: since, select: { contentVersion } }),
      db.exerciseSession.findMany({ where: since, select: { contentVersion, exerciseVersion: { select: { exercise: { select: { code: true } } } } } }),
    ]);
    const done = (t: Task) =>
      t.exerciseCode
        ? games.some((g) => g.exerciseVersion.exercise.code === t.exerciseCode && (!t.contentId || g.contentVersion?.contentId === t.contentId))
        : reads.some((r) => r.contentVersion.contentId === t.contentId);
    return {
      id: p.id, day, targetMinutes: p.targetMinutes, rulesetVersion: p.rulesetVersion, messages: p.messages as string[],
      tasks: (p.tasks as unknown as Task[]).map((t) => ({ ...t, done: done(t) })),
    };
  }
}
