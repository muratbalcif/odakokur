import { Module } from '@nestjs/common';
import { LearnersModule } from '../learners/learners.module';
import { GamificationController } from './gamification.controller';
import { GamificationService } from './gamification.service';

@Module({ imports: [LearnersModule], controllers: [GamificationController], providers: [GamificationService] })
export class GamificationModule {}
