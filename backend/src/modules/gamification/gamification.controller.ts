import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth } from '../../common/http';
import { LearnerQuery } from '../../common/session';
import { BadgeDto, GamificationService, SummaryDto } from './gamification.service';

@ApiTags('gamification')
@ApiBearerAuth()
@Controller('gamification')
export class GamificationController {
  constructor(private readonly gamification: GamificationService) {}

  /** Yıldızlar, bölgeler, duraklar ve oyun aşamaları */
  @ApiData(SummaryDto) @Get('summary')
  summary(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.gamification.summary(a.userId, q.learnerId);
  }

  /** Rozetler */
  @ApiData(BadgeDto, { list: true }) @Get('badges')
  badges(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.gamification.badges(a.userId, q.learnerId);
  }
}
