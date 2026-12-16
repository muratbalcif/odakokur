import { Module } from '@nestjs/common';
import { ContentModule } from '../content/content.module';
import { LearnersModule } from '../learners/learners.module';
import { ReadingController } from './reading.controller';
import { ReadingService } from './reading.service';

@Module({ imports: [LearnersModule, ContentModule], controllers: [ReadingController], providers: [ReadingService] })
export class ReadingModule {}
