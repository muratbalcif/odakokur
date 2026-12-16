import 'dotenv/config';
import { Prisma, PrismaClient } from '@prisma/client';
import { isDeepStrictEqual } from 'util';
import content from './content.json';
import { exerciseCatalog } from '../src/modules/exercises/rules';

const ages: Record<number, [number, number | null]> = { 1: [6, 8], 2: [9, 12], 3: [13, null] };

/** Tekrar çalıştırılabilir. Yayımlanmış bir sürümün metni değiştiyse durur: düzeltme yeni sürüm ister. */
export async function seed(db: PrismaClient) {
  await db.$transaction(
    async (tx) => {
      for (const c of content) {
        const [ageMin, ageMax] = ages[c.level];
        const meta = { type: 'READING' as const, level: c.level, ageMin, ageMax, region: c.region };
        const { id: contentId } = await tx.content.upsert({ where: { slug: c.slug }, create: { slug: c.slug, ...meta }, update: meta });
        const data = { title: c.title, text: c.text, wordCount: c.wordCount, words: c.words as Prisma.JsonObject, ordering: c.ordering };
        const old = await tx.contentVersion.findUnique({
          where: { contentId_version: { contentId, version: c.version } },
          include: { questions: { orderBy: { position: 'asc' }, select: { prompt: true, options: true, answer: true } } },
        });
        if (old) {
          const { title, text, wordCount, words, ordering, questions } = old;
          if (!isDeepStrictEqual(JSON.parse(JSON.stringify({ title, text, wordCount, words, ordering, questions })), JSON.parse(JSON.stringify({ ...data, questions: c.questions })))) {
            throw new Error(`${c.slug} v${c.version} yayımlanmış ama içeriği değişmiş; yeni sürüm numarası verin`);
          }
          continue;
        }
        const v = await tx.contentVersion.create({ data: { contentId, version: c.version, ...data, questions: { create: c.questions.map((q, position) => ({ ...q, position })) } } });
        await tx.contentVersion.update({ where: { id: v.id }, data: { publishedAt: new Date() } });
      }
      for (const { code, category, title, version, rules } of exerciseCatalog) {
        const e = await tx.exercise.upsert({ where: { code }, create: { code, category, title }, update: { category, title } });
        const old = await tx.exerciseVersion.findUnique({ where: { exerciseId_version: { exerciseId: e.id, version } } });
        if (old && !isDeepStrictEqual(old.rules, JSON.parse(JSON.stringify(rules)))) throw new Error(`${code} v${version} kuralları değişmiş; yeni sürüm numarası verin`);
        if (!old) await tx.exerciseVersion.create({ data: { exerciseId: e.id, version, rules: rules as unknown as Prisma.JsonObject } });
      }
    },
    { timeout: 60_000 },
  );
}

if (require.main === module) {
  const db = new PrismaClient();
  seed(db)
    .then(() => console.log('İçerik ve egzersizler hazır'))
    .catch((e: Error) => {
      console.error(e.message);
      process.exitCode = 1;
    })
    .finally(() => db.$disconnect());
}
