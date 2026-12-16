import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { SwaggerModule } from '@nestjs/swagger';
import { Logger } from 'nestjs-pino';
import { AppModule } from './app.module';
import { config } from './config/config';
import { openapi, setup } from './setup';

async function main() {
  const app = setup(await NestFactory.create<NestExpressApplication>(AppModule, { bufferLogs: true }));
  app.useLogger(app.get(Logger));
  if (!config.production) SwaggerModule.setup('docs', app, openapi(app));
  await app.listen(config.port);
}
void main();
