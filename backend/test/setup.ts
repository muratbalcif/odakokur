import './env';
import { PrismaClient } from '@prisma/client';
import { execFileSync } from 'child_process';
import { seed } from '../prisma/seed';

/** Test veritabanını sıfırdan kurar; böylece bütün migration'lar her seferinde denenir. */
export default async function setup() {
  const admin = new PrismaClient({ datasourceUrl: process.env.TEST_ADMIN_URL });
  await admin.$executeRawUnsafe('DROP DATABASE IF EXISTS odakokur_test WITH (FORCE)');
  await admin.$executeRawUnsafe('CREATE DATABASE odakokur_test');
  await admin.$disconnect();
  execFileSync('npx', ['prisma', 'migrate', 'deploy'], { stdio: 'pipe' });
  // Şema ile migration'lar arasında fark varsa komut hata verir.
  execFileSync('npx', ['prisma', 'migrate', 'diff', '--from-url', process.env.DATABASE_URL!, '--to-schema-datamodel', 'prisma/schema.prisma', '--exit-code'], { stdio: 'pipe' });
  const db = new PrismaClient();
  await seed(db);
  await db.$disconnect();
}
