/** Uygulamadaki `Attempt` ile aynı kurallar (app/lib/store.dart). */
export function wordsPerMinute(words: number, activeMs: number): number | null {
  const v = (words * 60000) / activeMs;
  // shortcut: sabit sınırlar, pilot verisiyle kalibre edilmeli.
  return v < 10 || v > 700 ? null : Math.round(v);
}
export const comprehension = (correct: number, total: number) => Math.round((correct * 100) / total);
/** Yıldız hıza değil anlamaya verilir. */
export const readingStars = (correct: number, total: number) => {
  const c = comprehension(correct, total);
  return c === 100 ? 3 : c >= 50 ? 2 : 1;
};
