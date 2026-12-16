import { Module } from '@nestjs/common';
import { ContentModule } from '../content/content.module';
import { LearnersModule } from '../learners/learners.module';
import { ExercisesController } from './exercises.controller';
import { ExercisesService } from './exercises.service';

@Module({ imports: [LearnersModule, ContentModule], controllers: [ExercisesController], providers: [ExercisesService] })
export class ExercisesModule {}
