import { contentLevel } from './evaluator';
import { plan } from './planner';
import { evaluate, levelChange, stageFor } from './rules';
import { ruleset as r } from './ruleset';
import type { EngineInput } from './types';

const at = (n: number) => new Date(Date.UTC(2026, 10, 1, 9, n));
const reads = (list: [wpm: number | null, comprehension: number][], over: object = {}) =>
  list.map(([wpm, comprehension], n) => ({ contentId: `c2-${n}`, level: 2, wpm, comprehension, first: true, at: at(n), ...over }));
const play = (code: string, category: string, stars: number[], stage = 2) => stars.map((s, n) => ({ code, category, contentId: null, stage, stars: s, at: at(100 + n) }));
const input = (over: Partial<EngineInput> = {}): EngineInput => ({
  ageBand: 'AGE_9_12', goalMinutes: 15, today: '2026-12-15', ageLevel: 2, levelOffset: 0, levelChangedAt: null,
  readings: [], games: [], days: [],
  contents: [1, 2, 3].flatMap((level) => Array.from({ length: 10 }, (_, n) => ({ id: `c${level}-${n}`, title: `T${level}-${n}`, level, region: n < 6 ? n + 1 : null, minutes: 2 }))),
  exercises: [
    ...['COLOR_TRAP', 'LETTER_FIND', 'NUMBER_TABLE', 'ODD_ONE_OUT'].map((code) => ({ code, category: 'ATTENTION', maxStage: 5 })),
    { code: 'LIGHT_SEQUENCE', category: 'MEMORY', maxStage: 5 },
    ...['ORDERING', 'WORD_HUNT'].map((code) => ({ code, category: 'LANGUAGE', maxStage: null })),
    ...['PACED_READING', 'WORD_GROUPS'].map((code) => ({ code, category: 'SPEED', maxStage: null })),
  ],
  ...over,
});
const codes = (i: EngineInput) => evaluate(i, r).hits.map((h) => h.code);
const today = (i: EngineInput) => plan(i, evaluate(i, r), 1, r)[0];
const minutes = (i: EngineInput, area: string) => today(i).filter((t) => t.area === area).reduce((s, t) => s + t.minutes, 0);

describe('okuma ve anlama', () => {
  test('hız artıp anlama düşerse tempo artmaz', () => {
    const i = input({ readings: reads([[100, 100], [100, 100], [100, 100], [130, 75], [130, 75], [130, 75]]) });
    expect(codes(i)).toContain('READ_001');
    expect(evaluate(i, r).targetWpm).toBe(130);
  });
  test('hız yüksek ama anlama yetersizse tempo düşer, düzey yükselmez', () => {
    const i = input({ readings: reads([[300, 50], [320, 50], [340, 55]]) });
    const e = evaluate(i, r);
    expect(e.hits.map((h) => h.code)).toContain('COMP_001');
    expect(e.targetWpm).toBe(288);
    expect(levelChange(i, e.metrics, r)).toBeNull();
    expect(minutes(i, 'LANGUAGE')).toBeGreaterThanOrEqual(minutes(i, 'SPEED'));
  });
  test('ikisi birlikte gelişirse tempo kademeli artar', () => {
    const i = input({ readings: reads([[100, 75], [100, 75], [100, 75], [120, 100], [120, 100], [120, 100]]) });
    expect(codes(i)).toContain('PROG_001');
    expect(evaluate(i, r).targetWpm).toBe(132);
  });
  test('tekrar okumalar ve başka düzeyler ölçüme girmez', () => {
    const base = reads([[100, 100], [100, 100], [100, 100]]);
    const noise = [...reads([[400, 0], [400, 0], [400, 0]], { first: false, at: at(50) }), ...reads([[400, 0], [400, 0], [400, 0]], { level: 1, at: at(51) })];
    expect(evaluate(input({ readings: [...base, ...noise] }), r).metrics.comprehension).toEqual(evaluate(input({ readings: base }), r).metrics.comprehension);
  });
});

describe('yetersiz veri', () => {
  test('ölçüm null kalır, kimse başarısız sayılmaz, yine de plan çıkar', () => {
    const i = input({ readings: reads([[100, 0], [100, 0]]), games: play('COLOR_TRAP', 'ATTENTION', [1, 1]) });
    const { metrics: m, hits, targetWpm } = evaluate(i, r);
    expect([m.reading.wpm, m.comprehension.average, m.attention.averageStars, m.memory.averageStars, targetWpm]).toEqual([null, null, null, null, null]);
    expect(hits.map((h) => h.code)).toEqual(['DATA_001']);
    expect(levelChange(i, m, r)).toBeNull();
    expect(today(input()).some((t) => t.area === 'READING')).toBe(true);
    expect(today(input()).some((t) => t.area === 'SPEED')).toBe(false);
  });
  test('6–8 yaşta hız hedefi ve tempolu okuma yoktur', () => {
    const i = input({ ageBand: 'AGE_6_8', ageLevel: 1, goalMinutes: 30, readings: reads([[null, 100], [null, 100], [null, 100]], { level: 1 }) });
    expect(evaluate(i, r).targetWpm).toBeNull();
    expect(plan(i, evaluate(i, r), 7, r).flat().some((t) => t.exerciseCode === 'PACED_READING' || t.targetWpm !== null)).toBe(false);
  });
});

describe('dikkat ve hafıza', () => {
  test('düşük dikkat daha çok dikkat çalışması getirir', () => {
    const low = input({ goalMinutes: 10, games: play('COLOR_TRAP', 'ATTENTION', [1, 1, 1, 2]) });
    const high = input({ goalMinutes: 10, games: play('COLOR_TRAP', 'ATTENTION', [3, 3, 3, 3]) });
    expect(codes(low)).toContain('ATT_001');
    expect(codes(high)).toContain('ATT_002');
    const week = (i: EngineInput) => plan(i, evaluate(i, r), 7, r).flat().filter((t) => t.area === 'ATTENTION').length;
    expect(week(low)).toBeGreaterThan(week(high));
  });
  test('düşük hafıza daha kolay aşamayla planda yer alır', () => {
    const i = input({ games: play('LIGHT_SEQUENCE', 'MEMORY', [1, 1, 1], 3) });
    expect(codes(i)).toContain('MEM_001');
    expect(today(i).find((t) => t.area === 'MEMORY')).toMatchObject({ exerciseCode: 'LIGHT_SEQUENCE', stage: 2, ruleCode: 'MEM_001' });
  });
  test('aşama bir basamak değişir, tek kötü sonuçla düşmez, üst sınırı aşmaz', () => {
    const s = (stars: number[], stage: number) => stageFor(input({ games: play('COLOR_TRAP', 'ATTENTION', stars, stage) }), 'COLOR_TRAP', 5, r).stage;
    expect([s([], 1), s([3], 2), s([3, 3], 2), s([1], 3), s([1, 1, 1], 3), s([1, 1, 1], 1), s([3, 3, 3], 5)]).toEqual([1, 2, 3, 3, 2, 1, 5]);
  });
});

describe('metin düzeyi', () => {
  const change = (i: EngineInput) => levelChange(i, evaluate(i, r).metrics, r)?.code ?? null;
  test('üç düşük sonuçla bir iner, başarıyla geri çıkar, yaş düzeyini aşmaz', () => {
    expect(change(input({ readings: reads([[100, 25], [100, 25]]) }))).toBeNull();
    expect(change(input({ readings: reads([[100, 25], [100, 50], [100, 25]]) }))).toBe('LEVEL_001');
    const easy = { levelOffset: -1, levelChangedAt: at(0) };
    expect(contentLevel(input(easy))).toBe(1);
    expect(change(input({ ...easy, readings: reads([[100, 100], [100, 100], [100, 100]], { level: 1, at: at(5) }) }))).toBe('LEVEL_002');
    expect(change(input({ readings: reads([[100, 100], [100, 100], [100, 100]]) }))).toBeNull();
    expect(change(input({ ageLevel: 1, readings: reads([[100, 0], [100, 0], [100, 0]], { level: 1 }) }))).toBeNull();
  });
  test('düzey değişikliğinden önceki okumalar yeni karar doğurmaz', () => {
    expect(change(input({ levelChangedAt: at(10), readings: reads([[100, 0], [100, 0], [100, 0]]) }))).toBeNull();
  });
});

describe('plan', () => {
  const days = (list: string[], activeMs = 900_000) => list.map((day) => ({ day, activeMs }));
  test('uzun aradan sonra kısa plan', () => {
    const i = input({ goalMinutes: 30, days: days(['2026-12-01']) });
    expect(codes(i)).toContain('CONS_001');
    expect(today(i).reduce((s, t) => s + t.minutes, 0)).toBeLessThanOrEqual(6);
    // Aynı gün çalışmaya başlamak planı birden uzatmaz.
    expect(codes(input({ days: days(['2026-12-01', '2026-12-15']) }))).toContain('CONS_001');
  });
  test('düzenli çalışan devam eder', () => {
    const i = input({ days: days(['2026-12-08', '2026-12-09', '2026-12-10', '2026-12-11', '2026-12-12', '2026-12-14']) });
    expect(codes(i)).toContain('CONS_002');
  });
  test('hedefi aşmaz, aynı egzersizi tekrarlamaz, var olan içeriği kullanır', () => {
    for (const goalMinutes of [5, 10, 15, 30, 60]) {
      const i = input({ goalMinutes, readings: reads([[100, 80], [105, 80], [110, 80]]) });
      const t = today(i);
      expect(t.reduce((s, x) => s + x.minutes, 0)).toBeLessThanOrEqual(goalMinutes + 1);
      const keys = t.map((x) => `${x.exerciseCode}/${x.exerciseCode ? '' : x.contentId}`);
      expect(new Set(keys).size).toBe(keys.length);
      expect(t.every((x) => !x.contentId || i.contents.some((c) => c.id === x.contentId))).toBe(true);
    }
    expect(today(input({ contents: [], exercises: [] }))).toEqual([]);
  });
  test('en kısa hedefte bile hafta içinde her alana yer verir', () => {
    for (const stars of [1, 3]) {
      const i = input({ goalMinutes: 5, readings: reads([[100, 100], [100, 100], [100, 100]]), games: [...play('COLOR_TRAP', 'ATTENTION', [stars, stars, stars]), ...play('LIGHT_SEQUENCE', 'MEMORY', [3, 3, 3])] });
      const week = plan(i, evaluate(i, r), 7, r).flat();
      expect(new Set(week.map((t) => t.area)).size).toBe(5);
    }
  });
  test('hafta boyunca dikkat oyunları ve metinler döner', () => {
    const i = input();
    const week = plan(i, evaluate(i, r), 7, r);
    const warmups = week.map((d) => d.find((t) => t.area === 'ATTENTION')!.exerciseCode);
    expect(warmups.every((c, n) => n === 0 || c !== warmups[n - 1])).toBe(true);
    const texts = week.flat().filter((t) => t.area === 'READING').map((t) => t.contentId);
    expect(new Set(texts.slice(0, 7)).size).toBe(7);
  });
  test('aynı girdi aynı sonucu verir', () => {
    const make = () => input({ readings: reads([[100, 75], [110, 50], [120, 100]]), games: play('COLOR_TRAP', 'ATTENTION', [1, 2, 1]) });
    const run = () => JSON.stringify([evaluate(make(), r), plan(make(), evaluate(make(), r), 7, r)]);
    expect(run()).toBe(run());
  });
  test('farklı performans farklı plan üretir', () => {
    expect(today(input({ games: play('COLOR_TRAP', 'ATTENTION', [1, 1, 1]) }))).not.toEqual(today(input({ games: play('LIGHT_SEQUENCE', 'MEMORY', [1, 1, 1]) })));
  });
});
