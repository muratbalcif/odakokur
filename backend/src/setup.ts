import { ValidationError, ValidationPipe } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppError } from './common/errors';
import { config } from './config/config';

const messages = (e: ValidationError[]): string[] => e.flatMap((x) => [...Object.values(x.constraints ?? {}), ...messages(x.children ?? [])]);

/** Canlı sunucu ve testler aynı ayarla çalışır. */
export function setup(app: NestExpressApplication) {
  app.setGlobalPrefix('api/v1', { exclude: ['health'] });
  app.set('trust proxy', config.trustProxy);
  app.disable('x-powered-by');
  app.useGlobalPipes(
    new ValidationPipe({ transform: true, whitelist: true, forbidNonWhitelisted: true, exceptionFactory: (e) => new AppError('INVALID_REQUEST', messages(e)) }),
  );
  app.enableShutdownHooks();
  return app;
}

export function openapi(app: NestExpressApplication) {
  const doc = new DocumentBuilder().setTitle('OdakOkur API').setVersion('1.0').addServer('http://localhost:3000', 'Yerel geliştirme').addBearerAuth().build();
  const api = SwaggerModule.createDocument(app, doc, { operationIdFactory: (c, method) => `${c.replace('Controller', '').toLowerCase()}_${method}` });
  // Girişsiz uçlar sözleşmede açıkça belirtilir.
  for (const path of Object.values(api.paths)) for (const op of [path.get, path.post, path.patch, path.delete]) if (op) op.security ??= [];
  return api;
}
