import { Global, Module } from '@nestjs/common';
import { RedisService } from '../cache/redis.service';
import { PrismaService } from '../database/prisma.service';
import { AuditService } from '../modules/audit/audit.service';

@Global()
@Module({ providers: [PrismaService, RedisService, AuditService], exports: [PrismaService, RedisService, AuditService] })
export class CoreModule {}
