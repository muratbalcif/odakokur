import { Module } from '@nestjs/common';
import { LearnersModule } from '../learners/learners.module';
import { ProgressModule } from '../progress/progress.module';
import { LearningPlansController } from './learning-plans.controller';
import { LearningPlansService } from './learning-plans.service';

@Module({ imports: [LearnersModule, ProgressModule], controllers: [LearningPlansController], providers: [LearningPlansService] })
export class LearningPlansModule {}
