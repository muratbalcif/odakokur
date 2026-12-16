import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import { ApiExcludeController } from '@nestjs/swagger';
import { RedisService } from '../cache/redis.service';
import { Public } from '../common/http';
import { PrismaService } from '../database/prisma.service';

@ApiExcludeController()
@Controller('health')
export class HealthController {
  constructor(
    private readonly db: PrismaService,
    private readonly redis: RedisService,
  ) {}

  @Public()
  @Get()
  async check() {
    try {
      await Promise.all([this.db.$queryRaw`SELECT 1`, this.redis.ping()]);
    } catch {
      throw new ServiceUnavailableException();
    }
    return { status: 'ok' };
  }
}
