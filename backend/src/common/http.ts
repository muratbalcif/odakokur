import { applyDecorators, CallHandler, createParamDecorator, ExecutionContext, Injectable, NestInterceptor, SetMetadata, Type } from '@nestjs/common';
import { ApiExtraModels, ApiHeader, ApiResponse, getSchemaPath } from '@nestjs/swagger';
import { Type as Transform } from 'class-transformer';
import { IsInt, isUUID, Max, Min } from 'class-validator';
import type { Request } from 'express';
import { map } from 'rxjs';
import { AppError } from './errors';

export interface Auth {
  userId: string;
  sessionId: string;
  authenticatedAt: Date;
}
export type AuthRequest = Request & { auth?: Auth };

export const IS_PUBLIC = 'public';
export const Public = () => SetMetadata(IS_PUBLIC, true);

export const CurrentAuth = createParamDecorator((_: unknown, c: ExecutionContext) => c.switchToHttp().getRequest<AuthRequest>().auth!);

export const IdempotencyKey = createParamDecorator((_: unknown, c: ExecutionContext) => {
  const key = c.switchToHttp().getRequest<Request>().header('idempotency-key');
  if (!isUUID(key)) throw new AppError('INVALID_REQUEST', ['Idempotency-Key başlığı UUID olmalı']);
  return key!.toLowerCase();
});
export const ApiIdempotent = () =>
  ApiHeader({ name: 'Idempotency-Key', required: true, schema: { type: 'string', format: 'uuid' }, description: 'Kayıt için cihazda bir kez üretilir; yeniden denemede aynısı gönderilir' });

/** Liste yanıtı: sayfa bilgisi `meta` alanına gider. */
export class Page<T> {
  constructor(
    readonly items: T[],
    readonly meta: { page: number; limit: number; total: number },
  ) {}
}

export class PageQuery {
  @Transform(() => Number) @IsInt() @Min(1) @Max(10000)
  page: number = 1;

  @Transform(() => Number) @IsInt() @Min(1) @Max(100)
  limit: number = 20;
}
export const paging = (q: PageQuery) => ({ skip: (q.page - 1) * q.limit, take: q.limit });

@Injectable()
export class EnvelopeInterceptor implements NestInterceptor {
  intercept(_: ExecutionContext, next: CallHandler) {
    return next.handle().pipe(
      map((v) => (v instanceof Page ? { success: true, data: v.items, meta: v.meta } : { success: true, data: v ?? null, meta: null })),
    );
  }
}

/** Swagger'da yanıtı ortak zarfla gösterir. */
export const ApiData = (type: Type, opt: { status?: number; list?: boolean; paged?: boolean } = {}) =>
  applyDecorators(
    ApiExtraModels(type),
    ApiResponse({
      status: opt.status ?? 200,
      schema: {
        required: ['success', 'data', 'meta'],
        properties: {
          success: { type: 'boolean', enum: [true] },
          data: opt.list || opt.paged ? { type: 'array', items: { $ref: getSchemaPath(type) } } : { $ref: getSchemaPath(type) },
          meta: opt.paged
            ? { type: 'object', required: ['page', 'limit', 'total'], properties: { page: { type: 'integer' }, limit: { type: 'integer' }, total: { type: 'integer' } } }
            : { type: 'object', nullable: true },
        },
      },
    }),
  );
