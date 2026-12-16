import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { writeFileSync } from 'fs';
import { AppModule } from './app.module';
import { openapi, setup } from './setup';

/** Sözleşme dosyasını koddan üretir: npm run openapi */
async function main() {
  const app = setup(await NestFactory.create<NestExpressApplication>(AppModule, { logger: false }));
  writeFileSync('openapi.json', `${JSON.stringify(openapi(app), null, 2)}\n`);
  await app.close();
}
void main();
