import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth } from '../../common/http';
import { LearnerQuery } from '../../common/session';
import { DayDto, OverviewDto, ProgressService, ReadingPointDto, WeekDto } from './progress.service';

@ApiTags('progress')
@ApiBearerAuth()
@Controller('progress')
export class ProgressController {
  constructor(private readonly progress: ProgressService) {}

  /** Bugün, bu hafta ve toplam */
  @ApiData(OverviewDto) @Get('overview')
  overview(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.progress.overview(a.userId, q.learnerId);
  }

  /** Son 30 gün */
  @ApiData(DayDto, { list: true }) @Get('daily')
  daily(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.progress.daily(a.userId, q.learnerId);
  }

  /** Son 12 hafta */
  @ApiData(WeekDto, { list: true }) @Get('weekly')
  weekly(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.progress.weekly(a.userId, q.learnerId);
  }

  /** Okuma gelişimi: her metnin ilk okunuşu */
  @ApiData(ReadingPointDto, { list: true }) @Get('reading')
  reading(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.progress.reading(a.userId, q.learnerId);
  }
}
