/**
 * shortcut: gün sınırı bütün kullanıcılar için Türkiye saatidir; yurt dışına açılınca profile saat dilimi eklenmeli.
 */
export const ZONE = 'Europe/Istanbul';
const fmt = new Intl.DateTimeFormat('en-CA', { timeZone: ZONE, year: 'numeric', month: '2-digit', day: '2-digit' });
export const dayOf = (d: Date) => fmt.format(d);
export const addDays = (day: string, n: number) => new Date(Date.parse(`${day}T00:00:00Z`) + n * 86400_000).toISOString().slice(0, 10);

/** Bugün henüz çalışılmadıysa dünkü seri bozulmuş sayılmaz. */
export function streak(days: Set<string>, today: string): number {
  let d = days.has(today) ? today : addDays(today, -1);
  let n = 0;
  for (; days.has(d); d = addDays(d, -1)) n++;
  return n;
}
