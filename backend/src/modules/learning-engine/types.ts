import type { AgeBand } from '@prisma/client';

export const areas = ['ATTENTION', 'READING', 'LANGUAGE', 'SPEED', 'MEMORY'] as const;
export type Area = (typeof areas)[number];
export type Status = 'INSUFFICIENT_DATA' | 'LOW' | 'ON_TARGET' | 'HIGH';
export type Trend = 'UP' | 'STABLE' | 'DOWN';

/** Motorun gördüğü her şey. Listeler eskiden yeniye sıralıdır. */
export interface EngineInput {
  ageBand: AgeBand;
  goalMinutes: number;
  /** Türkiye saatine göre bugün */
  today: string;
  ageLevel: number;
  levelOffset: number;
  levelChangedAt: Date | null;
  readings: { contentId: string; level: number; wpm: number | null; comprehension: number; first: boolean; at: Date }[];
  games: { code: string; category: string; contentId: string | null; stage: number | null; stars: number | null; at: Date }[];
  days: { day: string; activeMs: number }[];
  contents: { id: string; title: string; level: number; region: number | null; minutes: number }[];
  exercises: { code: string; category: string; maxStage: number | null }[];
}

export interface Metrics {
  level: number;
  reading: { samples: number; wpm: number | null; trend: Trend | null };
  comprehension: { samples: number; average: number | null; trend: Trend | null; status: Status };
  attention: { samples: number; averageStars: number | null; status: Status };
  memory: { samples: number; averageStars: number | null; status: Status };
  consistency: { activeDays: number; daysSinceLast: number | null; goalRate: number | null; status: 'NEW' | 'RETURNING' | 'REGULAR' | 'IRREGULAR' };
}

export interface Hit {
  code: string;
  area: string;
  reason: string;
  /** Kullanıcıya gösterilen sabit cümle */
  message: string;
}
export interface Evaluation {
  metrics: Metrics;
  hits: Hit[];
  weights: Record<Area, number>;
  /** Tempolu okumanın hedefi; hız ölçümü yoksa null */
  targetWpm: number | null;
  short: boolean;
}
export interface Task {
  area: Area;
  /** Okumada null */
  exerciseCode: string | null;
  contentId: string | null;
  contentTitle: string | null;
  stage: number | null;
  targetWpm: number | null;
  minutes: number;
  ruleCode: string;
  reason: string;
}
