import { Injectable } from '@nestjs/common';
import { ApiProperty } from '@nestjs/swagger';
import { PrismaService } from '../../database/prisma.service';
import { LearnersService, levelOf } from '../learners/learners.service';
import { addDays, dayOf } from '../progress/days';
import { ProgressService } from '../progress/progress.service';


type TaskType = 'WARMUP' | 'READING' | 'SPEED_DRILL';

export class TaskDto {
  @ApiProperty({ enum: ['WARMUP', 'READING', 'SPEED_DRILL'] })
  type: TaskType;
  done: boolean;
  /** Önerilen egzersiz; okumada null */
  exerciseCode: string | null;
  /** Önerilen metin; ısınmada null */
  contentId: string | null;
}

export class PlanDto {
  day: string;
  goalMs: number;
  activeMs: number;
  tasks: TaskDto[];
}

export class PlanDayDto {
  day: string;
  goalMs: number;
  activeMs: number;
  goalReached: boolean;
}

/** Programı kurallar üretir ve bugünkü kayıtlardan okur; uygulamadaki günlük antrenmanın aynısıdır. */
@Injectable()
export class LearningPlansService {
  constructor(
    private readonly db: PrismaService,
    private readonly learners: LearnersService,
    private readonly progress: ProgressService,
  ) {}

  async today(userId: string, learnerId: string): Promise<PlanDto> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const level = levelOf(l.ageBand);
    const order = [{ completedAt: 'asc' as const }, { id: 'asc' as const }];
    const [readings, games, exercises, contents, days] = await Promise.all([
      this.db.readingSession.findMany({ where: { learnerId, contentVersion: { content: { level } } }, orderBy: order, select: { completedAt: true, contentVersion: { select: { contentId: true } } } }),
      this.db.exerciseSession.findMany({ where: { learnerId }, orderBy: order, select: { completedAt: true, exerciseVersion: { select: { exercise: { select: { code: true, category: true } } } } } }),
      this.db.exercise.findMany({ where: { category: { in: ['ATTENTION', 'MEMORY'] } }, orderBy: { code: 'asc' } }),
      this.db.content.findMany({ where: { level, versions: { some: { publishedAt: { not: null } } } }, orderBy: [{ region: { sort: 'asc', nulls: 'last' } }, { slug: 'asc' }], select: { id: true } }),
      this.progress.days(learnerId),
    ]);
    const day = dayOf(new Date());
    const isToday = (s: { completedAt: Date }) => dayOf(s.completedAt) === day;
    const exercise = (g: (typeof games)[number]) => g.exerciseVersion.exercise;
    const isDrill = (g: (typeof games)[number]) => exercise(g).category === 'SPEED';
    const isWarmup = (g: (typeof games)[number]) => ['ATTENTION', 'MEMORY'].includes(exercise(g).category);
    /** En uzun süredir yapılmayan; hiç yapılmayan önce gelir. */
    const oldest = <T>(items: T[], last: (x: T) => number): T | undefined => items.reduce<T | undefined>((a, b) => (a === undefined || last(b) < last(a) ? b : a), undefined);

    const tasks: Record<TaskType, TaskDto> = {
      WARMUP: {
        type: 'WARMUP',
        done: games.some((g) => isToday(g) && isWarmup(g)),
        exerciseCode: oldest(exercises, (e) => games.findLastIndex((g) => exercise(g).code === e.code))?.code ?? null,
        contentId: null,
      },
      READING: {
        type: 'READING',
        done: readings.some(isToday),
        exerciseCode: null,
        contentId: oldest(contents, (c) => readings.findLastIndex((r) => r.contentVersion.contentId === c.id))?.id ?? null,
      },
      SPEED_DRILL: {
        type: 'SPEED_DRILL',
        done: games.some((g) => isToday(g) && isDrill(g)),
        exerciseCode: games.filter(isDrill).map((g) => exercise(g).code).at(-1) === 'PACED_READING' ? 'WORD_GROUPS' : 'PACED_READING',
        // Hız çalışması en son okunan metinle yapılır; ilk okumadan önce metni yoktur.
        contentId: readings.at(-1)?.contentVersion.contentId ?? null,
      },
    };
    // İlk gün önce ölçüm yapılır, çünkü hız çalışması o ölçüme dayanır.
    const steps: TaskType[] = readings.every(isToday) ? ['WARMUP', 'READING', 'SPEED_DRILL'] : ['WARMUP', 'SPEED_DRILL', 'READING'];
    return { day, goalMs: l.goalMinutes * 60_000, activeMs: days.find((d) => d.day === day)?.activeMs ?? 0, tasks: steps.map((s) => tasks[s]) };
  }

  async weekly(userId: string, learnerId: string): Promise<PlanDayDto[]> {
    const l = await this.learners.requireOwned(userId, learnerId);
    const byDay = new Map((await this.progress.days(learnerId)).map((d) => [d.day, d.activeMs]));
    const today = dayOf(new Date());
    const goalMs = l.goalMinutes * 60_000;
    return Array.from({ length: 7 }, (_, i) => addDays(today, i - 6)).map((day) => {
      const activeMs = byDay.get(day) ?? 0;
      return { day, goalMs, activeMs, goalReached: activeMs >= goalMs };
    });
  }
}
