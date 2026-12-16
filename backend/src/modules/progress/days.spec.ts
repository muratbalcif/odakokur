import { addDays, dayOf, streak } from './days';

test('gün sınırı Türkiye saatidir', () => {
  expect(dayOf(new Date('2026-12-15T20:59:59Z'))).toBe('2026-12-15');
  expect(dayOf(new Date('2026-12-15T21:00:00Z'))).toBe('2026-12-16');
  expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
});
test('seri dünden de sayılır, boş günde biter', () => {
  expect(streak(new Set(['2026-12-13', '2026-12-14']), '2026-12-15')).toBe(2);
  expect(streak(new Set(['2026-12-13', '2026-12-15']), '2026-12-15')).toBe(1);
  expect(streak(new Set(['2026-12-12']), '2026-12-15')).toBe(0);
});
