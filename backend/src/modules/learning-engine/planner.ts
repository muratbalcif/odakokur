import { dayOf } from '../progress/days';
import type { Ruleset } from './ruleset';
import { stageFor } from './rules';
import { Area, areas, EngineInput, Evaluation, Task } from './types';

type Pick = Omit<Task, 'area' | 'ruleCode' | 'reason'>;
/** Yapılanların anahtarları, eskiden yeniye. Seçim "en uzun süredir yapılmayan" kuralıyla döner. */
type History = string[];
const readKey = (id: string) => `READ/${id}`;
const useKey = (code: string, contentId: string | null = null) => `${code}/${contentId ?? ''}`;

const historyOf = (i: EngineInput): History =>
  [...i.readings.map((r) => ({ at: r.at, keys: [readKey(r.contentId)] })), ...i.games.map((g) => ({ at: g.at, keys: [useKey(g.code), useKey(g.code, g.contentId)] }))]
    .sort((a, b) => a.at.getTime() - b.at.getTime())
    .flatMap((x) => x.keys);

/** Eşitlikte listedeki sıra belirler; sonuç bu yüzden her zaman aynıdır. */
function oldest<T>(items: T[], history: History, key: (x: T) => string): T | undefined {
  return items.reduce<T | undefined>((a, b) => (a === undefined || history.lastIndexOf(key(b)) < history.lastIndexOf(key(a)) ? b : a), undefined);
}

function pick(area: Area, i: EngineInput, e: Evaluation, history: History, done: Pick[], r: Ruleset): Pick | null {
  const texts = i.contents.filter((c) => c.level === e.metrics.level);
  const unused = (category: string) => i.exercises.filter((x) => x.category === category && !done.some((p) => p.exerciseCode === x.code));
  const base = { contentId: null, contentTitle: null, stage: null, targetWpm: null };

  if (area === 'READING') {
    const c = oldest(texts.filter((c) => !done.some((p) => p.exerciseCode === null && p.contentId === c.id)), history, (c) => readKey(c.id));
    // Süreye sorular için bir dakika eklenir.
    return c ? { ...base, exerciseCode: null, contentId: c.id, contentTitle: c.title, minutes: c.minutes + 1 } : null;
  }
  if (area === 'ATTENTION' || area === 'MEMORY') {
    const x = oldest(unused(area), history, (x) => useKey(x.code));
    return x ? { ...base, exerciseCode: x.code, stage: stageFor(i, x.code, x.maxStage ?? 1, r).stage, minutes: r.plan.minutes[area] } : null;
  }
  if (area === 'LANGUAGE') {
    // Oyun içeriği yalnızca harita metinlerinde var ve metin önce okunmuş olmalı.
    const read = texts.filter((c) => c.region !== null && (history.includes(readKey(c.id)) || done.some((p) => p.exerciseCode === null && p.contentId === c.id)));
    const o = oldest(unused('LANGUAGE').flatMap((x) => read.map((c) => ({ x, c }))), history, ({ x, c }) => useKey(x.code, c.id));
    return o ? { ...base, exerciseCode: o.x.code, contentId: o.c.id, contentTitle: o.c.title, minutes: r.plan.minutes.LANGUAGE } : null;
  }
  // Hız çalışması en son okunan metinle yapılır; hedef tempo ölçülmediyse tempolu okuma önerilmez.
  const id = i.readings.at(-1)?.contentId;
  const c = i.contents.find((c) => c.id === id);
  const x = oldest(unused('SPEED').filter((x) => x.code !== 'PACED_READING' || e.targetWpm !== null), history, (x) => useKey(x.code));
  return c && x ? { ...base, exerciseCode: x.code, contentId: c.id, contentTitle: c.title, targetWpm: x.code === 'PACED_READING' ? e.targetWpm : null, minutes: r.plan.minutes.SPEED } : null;
}

const why = (area: Area, e: Evaluation) => {
  const related = area === 'LANGUAGE' ? ['COMP_001', 'READ_001', 'COMP_002'] : area === 'READING' ? ['COMP_001', 'DATA_001'] : area === 'ATTENTION' ? ['ATT_001'] : area === 'MEMORY' ? ['MEM_001'] : ['PROG_001', 'READ_002'];
  const h = e.hits.find((h) => related.includes(h.code));
  return h ? { ruleCode: h.code, reason: h.reason } : { ruleCode: 'SEL_001', reason: 'LEAST_RECENTLY_PRACTICED' };
};

function planDay(i: EngineInput, e: Evaluation, history: History, idle: (a: Area) => number, short: boolean, r: Ruleset): Task[] {
  const target = short ? Math.min(i.goalMinutes, r.plan.shortMinutes) : i.goalMinutes;
  const tasks: Task[] = [];
  const count = (a: Area) => tasks.filter((t) => t.area === a).length;
  let total = 0;
  while (total < target && tasks.length < r.plan.maxTasks) {
    const options = areas
      .filter((a) => count(a) < r.plan.maxPerArea && e.weights[a] > 0)
      .map((a) => ({ a, p: pick(a, i, e, history, tasks, r), w: (e.weights[a] * (1 + r.plan.stale.perDay * (idle(a) - 1))) / (count(a) + 1) }))
      // Hedef en çok bir dakika aşılır; ilk adım her durumda verilir.
      .filter((o) => o.p && (!tasks.length || total + o.p.minutes <= target + 1))
      .sort((x, y) => y.w - x.w || areas.indexOf(x.a) - areas.indexOf(y.a));
    if (!options.length) break;
    const { a, p } = options[0];
    tasks.push({ area: a, ...p!, ...why(a, e) });
    total += p!.minutes;
  }
  // Önce ısınma; aynı alanın ikinci çalışması ikinci tura kalır, arka arkaya gelmez.
  const round = (t: Task) => tasks.filter((x) => x.area === t.area).indexOf(t);
  return tasks.map((t) => ({ t, k: round(t) * areas.length + areas.indexOf(t.area) })).sort((x, y) => x.k - y.k).map((x) => x.t);
}

/** İlk gün bugünün planıdır. Sonraki günler, önceki planların yapıldığı varsayılarak bugünkü ölçümlerle öngörülür. */
export function plan(i: EngineInput, e: Evaluation, dayCount: number, r: Ruleset, first?: Task[]): Task[][] {
  const history = historyOf(i);
  // Alanın son çalışıldığı gün, bugüne göre (dün = -1)
  const last = new Map<string, number>();
  const ago = (at: Date) => Math.round((Date.parse(dayOf(at)) - Date.parse(i.today)) / 86400_000);
  for (const g of i.games) last.set(g.category, ago(g.at));
  for (const x of i.readings) last.set('READING', ago(x.at));
  return Array.from({ length: dayCount }, (_, n) => {
    const tasks = n === 0 && first ? first : planDay(i, e, history, (a) => Math.min(r.plan.stale.maxDays, Math.max(1, n - (last.get(a) ?? -Infinity))), e.short && n === 0, r);
    for (const t of tasks) {
      last.set(t.area, n);
      history.push(...(t.exerciseCode ? [useKey(t.exerciseCode), useKey(t.exerciseCode, t.contentId)] : [readKey(t.contentId!)]));
    }
    return tasks;
  });
}
