import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth } from '../../common/http';
import { LearnerQuery } from '../../common/session';
import { LearningPlansService, PlanDayDto, PlanDto } from './learning-plans.service';

@ApiTags('learning-plans')
@ApiBearerAuth()
@Controller('learning-plans')
export class LearningPlansController {
  constructor(private readonly plans: LearningPlansService) {}

  /** Bugünün adımları ve önerileri */
  @ApiData(PlanDto) @Get('today')
  today(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.plans.today(a.userId, q.learnerId);
  }

  /** Son yedi günde hedefe ulaşma */
  @ApiData(PlanDayDto, { list: true }) @Get('weekly')
  weekly(@CurrentAuth() a: Auth, @Query() q: LearnerQuery) {
    return this.plans.weekly(a.userId, q.learnerId);
  }
}
