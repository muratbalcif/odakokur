import { Module } from '@nestjs/common';
import { LearnersModule } from '../learners/learners.module';
import { ProgressModule } from '../progress/progress.module';
import { LearningEngineController } from './learning-engine.controller';
import { LearningEngineService } from './learning-engine.service';

@Module({ imports: [LearnersModule, ProgressModule], controllers: [LearningEngineController], providers: [LearningEngineService] })
export class LearningEngineModule {}
