/**
 * Öğrenme motorunun bütün eşikleri. Değer değişince `version` de değişir; eski kararlar kendi sürümünü taşır.
 * shortcut: eşikler başlangıç tahminidir, pilot verisiyle kalibre edilmeli.
 */
export const ruleset = {
  version: '1.0.0',
  /** Bir ortalama için gereken okuma; eğilim bunun iki katını ister. */
  readingWindow: 3,
  /** Dikkat ve hafızada değerlendirme için en az ve en çok oturum */
  gameMin: 3,
  gameWindow: 5,
  comprehension: { low: 60, high: 80, trendPoints: 10 },
  speed: { trendRatio: 0.08, min: 60, max: 350 },
  stars: { low: 1.7, high: 2.6 },
  /** Metin düzeyi: ortalama anlama `down` altındaysa iner, `up` ve üstündeyse yaş düzeyine döner */
  level: { down: 50, up: 80 },
  consistency: { breakDays: 7, windowDays: 14, regularDays: 6, weeklyDays: 5 },
  plan: {
    shortMinutes: 5,
    maxTasks: 8,
    maxPerArea: 2,
    /** Çalışılmayan her gün alanın ağırlığını artırır; güçlü alanlar böyle ihmal edilmez */
    stale: { perDay: 1, maxDays: 7 },
    minutes: { LANGUAGE: 2, ATTENTION: 2, MEMORY: 2, SPEED: 3 },
    weights: { READING: 3, LANGUAGE: 2, ATTENTION: 2, MEMORY: 1.5, SPEED: 1.8 },
  },
};
export type Ruleset = typeof ruleset;
