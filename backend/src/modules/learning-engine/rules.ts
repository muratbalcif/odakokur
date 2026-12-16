import { measure } from './evaluator';
import type { Ruleset } from './ruleset';
import type { Area, EngineInput, Evaluation, Hit, Metrics } from './types';

interface Rule extends Hit {
  when: (m: Metrics) => boolean;
  weights?: Partial<Record<Area, number>>;
  /** Tempo çarpanı; birden çok kural çalışırsa en düşüğü geçerlidir */
  pace?: number;
  short?: boolean;
}

/** Sıra önemlidir: kullanıcıya gösterilecek cümleler bu öncelikle gelir. */
const rules: Rule[] = [
  {
    code: 'CONS_001', area: 'CONSISTENCY', reason: 'RETURNING_AFTER_BREAK', message: 'Kısa bir çalışmayla yeniden başlayabilirsin.',
    when: (m) => m.consistency.status === 'RETURNING', short: true, pace: 1,
  },
  {
    code: 'COMP_001', area: 'COMPREHENSION', reason: 'COMPREHENSION_BELOW_TARGET', message: 'Bugün anlama çalışmalarına biraz daha ağırlık vereceğiz.',
    when: (m) => m.comprehension.status === 'LOW', weights: { READING: 1.5, LANGUAGE: 1.5, SPEED: -1.5 }, pace: 0.9,
  },
  {
    code: 'READ_001', area: 'READING', reason: 'SPEED_UP_COMPREHENSION_DOWN', message: 'Daha hızlı okuyorsun. Şimdi anlamayı da yakalamak için tempoyu koruyoruz.',
    when: (m) => m.reading.trend === 'UP' && m.comprehension.trend === 'DOWN', weights: { LANGUAGE: 1, SPEED: -1 }, pace: 1,
  },
  {
    code: 'COMP_002', area: 'COMPREHENSION', reason: 'COMPREHENSION_FALLING', message: 'Son metinlerde acele etmeden okumayı deneyelim.',
    when: (m) => m.comprehension.trend === 'DOWN' && m.reading.trend !== 'UP', weights: { LANGUAGE: 1 }, pace: 1,
  },
  {
    code: 'PROG_001', area: 'READING', reason: 'SPEED_AND_COMPREHENSION_UP', message: 'Okuman ve anlaman birlikte gelişiyor. Tempoyu biraz artırıyoruz.',
    when: (m) => m.reading.trend === 'UP' && m.comprehension.trend !== 'DOWN' && m.comprehension.status === 'HIGH', pace: 1.1,
  },
  {
    code: 'READ_002', area: 'READING', reason: 'COMPREHENSION_STABLE_HIGH', message: 'Okuma performansın istikrarlı. Küçük bir adım daha atabilirsin.',
    when: (m) => m.reading.wpm !== null && m.reading.trend !== 'UP' && m.comprehension.trend !== 'DOWN' && m.comprehension.status === 'HIGH', pace: 1.05,
  },
  {
    code: 'ATT_001', area: 'ATTENTION', reason: 'ATTENTION_BELOW_TARGET', message: 'Bugün dikkat oyunlarına biraz daha yer ayırdık.',
    when: (m) => m.attention.status === 'LOW', weights: { ATTENTION: 1.5 },
  },
  {
    code: 'ATT_002', area: 'ATTENTION', reason: 'ATTENTION_STABLE_HIGH', message: 'Dikkat oyunlarında çok iyi gidiyorsun.',
    when: (m) => m.attention.status === 'HIGH', weights: { ATTENTION: -1 },
  },
  {
    code: 'MEM_001', area: 'MEMORY', reason: 'MEMORY_BELOW_TARGET', message: 'Hafıza oyununda daha kısa sıralarla çalışacağız.',
    when: (m) => m.memory.status === 'LOW', weights: { MEMORY: 1.5 },
  },
  {
    code: 'MEM_002', area: 'MEMORY', reason: 'MEMORY_STABLE_HIGH', message: 'Hafıza oyununda çok iyi gidiyorsun.',
    when: (m) => m.memory.status === 'HIGH', weights: { MEMORY: -0.75 },
  },
  {
    code: 'CONS_002', area: 'CONSISTENCY', reason: 'REGULAR_PRACTICE', message: 'Düzenli çalışıyorsun, planına devam edelim.',
    when: (m) => m.consistency.status === 'REGULAR',
  },
  {
    code: 'DATA_001', area: 'READING', reason: 'INSUFFICIENT_READING_DATA', message: 'Seni daha iyi tanımak için birkaç metin okuyalım.',
    when: (m) => m.comprehension.status === 'INSUFFICIENT_DATA', weights: { READING: 1 },
  },
];

export function evaluate(input: EngineInput, r: Ruleset): Evaluation {
  const metrics = measure(input, r);
  const fired = rules.filter((x) => x.when(metrics));
  const weights = { ...r.plan.weights };
  for (const f of fired) for (const [a, w] of Object.entries(f.weights ?? {})) weights[a as Area] += w;
  const pace = Math.min(...fired.flatMap((f) => f.pace ?? []), Infinity);
  const { wpm } = metrics.reading;
  return {
    metrics,
    hits: fired.map(({ code, area, reason, message }) => ({ code, area, reason, message })),
    weights,
    targetWpm: wpm === null ? null : Math.min(r.speed.max, Math.max(r.speed.min, Math.round(wpm * (pace === Infinity ? 1 : pace)))),
    short: fired.some((f) => f.short),
  };
}

/** Metin düzeyi tek sonuçla değişmez: son değişiklikten sonra en az bir pencere dolusu ilk okuma ister. */
export function levelChange(i: EngineInput, m: Metrics, r: Ruleset): (Hit & { levelOffset: number }) | null {
  const { average } = m.comprehension;
  if (average === null) return null;
  if (i.levelOffset === 0 && i.ageLevel > 1 && average < r.level.down) {
    return { code: 'LEVEL_001', area: 'DIFFICULTY', reason: 'TEXT_LEVEL_DOWN', message: 'Bir süre daha kolay metinlerle çalışacağız.', levelOffset: -1 };
  }
  if (i.levelOffset < 0 && average >= r.level.up) {
    return { code: 'LEVEL_002', area: 'DIFFICULTY', reason: 'TEXT_LEVEL_UP', message: 'Yeni metin düzeyine hazırsın.', levelOffset: 0 };
  }
  return null;
}

/** Oyun aşaması: açılmış aşamayı aşmaz, bir seferde en çok bir basamak değişir. */
export function stageFor(i: EngineInput, code: string, maxStage: number, r: Ruleset): { stage: number; ruleCode: string; reason: string } {
  const played = i.games.filter((g) => g.code === code && g.stage !== null && g.stars !== null);
  const last = played.at(-1)?.stage;
  if (last == null) return { stage: 1, ruleCode: 'STAGE_001', reason: 'FIRST_STAGE' };
  // Yalnızca aynı aşamadaki sonuçlar karşılaştırılır.
  const recent = played.filter((g) => g.stage === last).slice(-r.gameMin).map((g) => g.stars!);
  const average = recent.reduce((a, b) => a + b, 0) / recent.length;
  if (recent.length >= 2 && average >= r.stars.high && last < maxStage) return { stage: last + 1, ruleCode: 'STAGE_002', reason: 'STAGE_UP' };
  if (recent.length >= r.gameMin && average < r.stars.low && last > 1) return { stage: last - 1, ruleCode: 'STAGE_003', reason: 'STAGE_DOWN' };
  return { stage: last, ruleCode: 'STAGE_004', reason: 'STAGE_KEPT' };
}
