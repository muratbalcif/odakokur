import { exerciseCatalog, exerciseStars } from '../exercises/rules';
import { comprehension, readingStars, wordsPerMinute } from './scoring';

test('hız ham ölçümden hesaplanır, gerçekçi olmayan süre hız vermez', () => {
  expect(wordsPerMinute(120, 60_000)).toBe(120);
  expect(wordsPerMinute(120, 5_000)).toBeNull();
  expect(wordsPerMinute(50, 3_600_000)).toBeNull();
});
test('yıldız anlamaya bağlıdır', () => {
  expect([3, 2, 1, 0].map((c) => readingStars(c, 3))).toEqual([3, 2, 1, 1]);
  expect(readingStars(2, 4)).toBe(2);
  expect(comprehension(2, 3)).toBe(67);
});
test('egzersiz yıldızı kural sürümünden gelir', () => {
  const rules = (c: string) => exerciseCatalog.find((e) => e.code === c)!.rules;
  expect([0, 1, 2, 3].map((e) => exerciseStars(rules('COLOR_TRAP'), e))).toEqual([3, 2, 2, 1]);
  expect(exerciseStars(rules('PACED_READING'), 0)).toBeNull();
});
