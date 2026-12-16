import { addDays } from '../progress/days';
import type { Ruleset } from './ruleset';
import type { EngineInput, Metrics, Status, Trend } from './types';

const mean = (l: number[]) => l.reduce((a, b) => a + b, 0) / l.length;
const round = (n: number) => Math.round(n * 100) / 100;

/** Son pencerenin ortalaması ile ondan öncekinin karşılaştırması. Veri yetmiyorsa null: sıfır sayılmaz. */
function trend(values: number[], window: number, threshold: (before: number) => number): Trend | null {
  if (values.length < window * 2) return null;
  const before = mean(values.slice(-window * 2, -window));
  const diff = mean(values.slice(-window)) - before;
  return diff >= threshold(before) ? 'UP' : diff <= -threshold(before) ? 'DOWN' : 'STABLE';
}
const status = (value: number | null, low: number, high: number): Status => (value === null ? 'INSUFFICIENT_DATA' : value < low ? 'LOW' : value >= high ? 'HIGH' : 'ON_TARGET');

export const contentLevel = (i: Pick<EngineInput, 'ageLevel' | 'levelOffset'>) => Math.max(1, i.ageLevel + i.levelOffset);

/** Ölçüm sayılan okumalar: yalnızca ilk okuma, geçerli metin düzeyi ve son düzey değişikliğinden sonrası. */
const measured = (i: EngineInput) => i.readings.filter((r) => r.first && r.level === contentLevel(i) && (!i.levelChangedAt || r.at > i.levelChangedAt));

function games(i: EngineInput, category: string, r: Ruleset) {
  const stars = i.games.filter((g) => g.category === category && g.stars !== null).map((g) => g.stars!).slice(-r.gameWindow);
  const averageStars = stars.length < r.gameMin ? null : round(mean(stars));
  return { samples: stars.length, averageStars, status: status(averageStars, r.stars.low, r.stars.high) };
}

function consistency(i: EngineInput, r: Ruleset): Metrics['consistency'] {
  const active = i.days.filter((d) => d.activeMs > 0);
  // Bugünkü çalışma aradan dönüşü gizlemesin diye önceki günlere bakılır.
  const last = active.filter((d) => d.day < i.today).at(-1)?.day ?? null;
  if (!active.length) return { activeDays: 0, daysSinceLast: null, goalRate: null, status: 'NEW' };
  const daysSinceLast = last ? (Date.parse(i.today) - Date.parse(last)) / 86400_000 : null;
  const window = active.filter((d) => d.day > addDays(i.today, -r.consistency.windowDays));
  return {
    activeDays: window.length,
    daysSinceLast,
    goalRate: window.length ? round(window.filter((d) => d.activeMs >= i.goalMinutes * 60_000).length / window.length) : null,
    status: daysSinceLast === null ? 'NEW' : daysSinceLast >= r.consistency.breakDays ? 'RETURNING' : window.length >= r.consistency.regularDays ? 'REGULAR' : 'IRREGULAR',
  };
}

export function measure(i: EngineInput, r: Ruleset): Metrics {
  const reads = measured(i);
  const n = r.readingWindow;
  const speeds = reads.flatMap((x) => (x.wpm === null ? [] : [x.wpm]));
  const scores = reads.map((x) => x.comprehension);
  const average = scores.length < n ? null : round(mean(scores.slice(-n)));
  return {
    level: contentLevel(i),
    reading: { samples: speeds.length, wpm: speeds.length < n ? null : Math.round(mean(speeds.slice(-n))), trend: trend(speeds, n, (b) => b * r.speed.trendRatio) },
    comprehension: { samples: scores.length, average, trend: trend(scores, n, () => r.comprehension.trendPoints), status: status(average, r.comprehension.low, r.comprehension.high) },
    attention: games(i, 'ATTENTION', r),
    memory: games(i, 'MEMORY', r),
    consistency: consistency(i, r),
  };
}
