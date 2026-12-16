/** Egzersiz kuralları. Yayımlanan sürüm değişmez; kural değişince yeni `version` eklenir. */
export interface ExerciseRules {
  /** Aşamasız egzersizde null */
  maxStage: number | null;
  /** [3 yıldız için en çok hata, 2 yıldız için en çok hata]; yıldız verilmiyorsa null */
  starErrors: [number, number] | null;
  content: 'required' | 'optional' | 'none';
}

const game = (code: string, category: string, title: string, content: ExerciseRules['content'] = 'none') => ({
  code, category, title, version: 1, rules: { maxStage: 5, starErrors: [0, 2], content } as ExerciseRules,
});
const stop = (code: string, title: string) => ({
  code, category: 'LANGUAGE', title, version: 1, rules: { maxStage: null, starErrors: [0, 2], content: 'required' } as ExerciseRules,
});
const drill = (code: string, title: string) => ({
  code, category: 'SPEED', title, version: 1, rules: { maxStage: null, starErrors: null, content: 'required' } as ExerciseRules,
});

export const exerciseCatalog = [
  game('NUMBER_TABLE', 'ATTENTION', 'Sayı tablosu'),
  game('LETTER_FIND', 'ATTENTION', 'Hedef harfi bul', 'optional'),
  game('COLOR_TRAP', 'ATTENTION', 'Renk tuzağı'),
  game('ODD_ONE_OUT', 'ATTENTION', 'Farklı olanı bul'),
  game('LIGHT_SEQUENCE', 'MEMORY', 'Işık sırası'),
  stop('WORD_HUNT', 'Kelime avı'),
  stop('ORDERING', 'Sıraya koy'),
  drill('PACED_READING', 'Tempolu okuma'),
  drill('WORD_GROUPS', 'Kelime grupları'),
];

export const exerciseStars = (r: ExerciseRules, errors: number) => (r.starErrors ? (errors <= r.starErrors[0] ? 3 : errors <= r.starErrors[1] ? 2 : 1) : null);
