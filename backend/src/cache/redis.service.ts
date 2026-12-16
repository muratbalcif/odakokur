import { Injectable, Logger, OnModuleDestroy } from '@nestjs/common';
import Redis from 'ioredis';
import { config } from '../config/config';

@Injectable()
export class RedisService extends Redis implements OnModuleDestroy {
  constructor() {
    super(config.redisUrl, { maxRetriesPerRequest: 2 });
    this.on('error', (e) => new Logger('Redis').error(e.message));
  }

  async onModuleDestroy() {
    await this.quit().catch(() => undefined);
  }

  /** Penceredeki kaçıncı istek olduğunu ve pencerenin bitmesine kalan saniyeyi döndürür. */
  async hit(key: string, windowSec: number): Promise<[count: number, ttl: number]> {
    // Sayaç ile süresi tek adımda yazılır; arada kopma süresiz kilit bırakmasın.
    return (await this.eval(
      "local c=redis.call('INCR',KEYS[1]) if c==1 then redis.call('EXPIRE',KEYS[1],ARGV[1]) end return {c,redis.call('TTL',KEYS[1])}",
      1,
      key,
      windowSec,
    )) as [number, number];
  }
}
