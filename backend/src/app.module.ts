import { Module } from '@nestjs/common';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { randomUUID } from 'crypto';
import { LoggerModule } from 'nestjs-pino';
import { CoreModule } from './common/core.module';
import { ErrorFilter } from './common/errors';
import { EnvelopeInterceptor } from './common/http';
import { RateLimitGuard } from './common/rate-limit';
import { HealthController } from './health/health.controller';
import { ContentModule } from './modules/content/content.module';
import { ExercisesModule } from './modules/exercises/exercises.module';
import { GamificationModule } from './modules/gamification/gamification.module';
import { AuthGuard } from './modules/identity/auth.guard';
import { IdentityModule } from './modules/identity/identity.module';
import { LearnersModule } from './modules/learners/learners.module';
import { LearningEngineModule } from './modules/learning-engine/learning-engine.module';
import { LearningPlansModule } from './modules/learning-plans/learning-plans.module';
import { ProgressModule } from './modules/progress/progress.module';
import { ReadingModule } from './modules/reading/reading.module';
import { UsersModule } from './modules/users/users.module';

@Module({
  imports: [
    LoggerModule.forRoot({
      pinoHttp: {
        level: process.env.LOG_LEVEL ?? 'info',
        genReqId: (_, res) => {
          const id = randomUUID();
          res.setHeader('X-Request-Id', id);
          return id;
        },
        // Başlık, sorgu, gövde ve IP yazılmaz: içlerinde belirteç ve profil kimliği olabilir.
        serializers: {
          req: (r: { id: string; method: string; url: string }) => ({ id: r.id, method: r.method, path: r.url.split('?')[0] }),
          res: (r: { statusCode: number }) => ({ status: r.statusCode }),
          err: (e: { type: string }) => ({ type: e.type }),
        },
      },
    }),
    CoreModule, IdentityModule, UsersModule, LearnersModule, ContentModule, ReadingModule, ExercisesModule, ProgressModule, GamificationModule, LearningPlansModule, LearningEngineModule,
  ],
  controllers: [HealthController],
  providers: [
    { provide: APP_GUARD, useClass: RateLimitGuard },
    { provide: APP_GUARD, useClass: AuthGuard },
    { provide: APP_INTERCEPTOR, useClass: EnvelopeInterceptor },
    { provide: APP_FILTER, useClass: ErrorFilter },
  ],
})
export class AppModule {}
