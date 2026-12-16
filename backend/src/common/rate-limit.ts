import { CanActivate, ExecutionContext, Injectable, SetMetadata } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { createHash } from 'crypto';
import type { Response } from 'express';
import { RedisService } from '../cache/redis.service';
import { AppError } from './errors';
import type { AuthRequest } from './http';

const LIMIT = 'limit';
type Limit = { max: number; windowSec: number; perEmail?: number };
/** Uca özel sınır; `perEmail` aynı pencerede tek e-postaya izin verilen istek sayısıdır. */
export const RateLimit = (l: Limit) => SetMetadata(LIMIT, l);

/** Önce çalışır: geçersiz belirteçle gelen istekler de sayılır. */
@Injectable()
export class RateLimitGuard implements CanActivate {
  constructor(
    private readonly redis: RedisService,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(c: ExecutionContext) {
    const req = c.switchToHttp().getRequest<AuthRequest>();
    const res = c.switchToHttp().getResponse<Response>();
    const own = this.reflector.get<Limit>(LIMIT, c.getHandler());
    // Okullarda çok kişi aynı IP'yi paylaşır; genel sınır bu yüzden geniş.
    const limit = own ?? { max: 600, windowSec: 60 };
    const scope = own ? `${c.getClass().name}.${c.getHandler().name}` : 'all';
    await this.check(res, `rl:${scope}:ip:${req.ip}`, limit.max, limit.windowSec);
    const email: unknown = req.body?.email;
    if (limit.perEmail && typeof email === 'string') {
      const h = createHash('sha256').update(email.trim().toLowerCase()).digest('hex').slice(0, 32);
      await this.check(res, `rl:${scope}:email:${h}`, limit.perEmail, limit.windowSec);
    }
    return true;
  }

  private async check(res: Response, key: string, max: number, windowSec: number) {
    const [count, ttl] = await this.redis.hit(key, windowSec);
    if (count > max) {
      res.setHeader('Retry-After', Math.max(ttl, 1));
      throw new AppError('RATE_LIMITED');
    }
  }
}
