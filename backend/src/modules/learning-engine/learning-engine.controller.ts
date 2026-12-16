import { Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth, PageQuery } from '../../common/http';
import { DecisionDto, LearningPlanDto, LearningProfileDto, PlannedDayDto, RecommendationsDto } from './learning-engine.dto';
import { LearningEngineService } from './learning-engine.service';

@ApiTags('learning-engine')
@ApiBearerAuth()
@Controller('learners/:learnerId')
export class LearningEngineController {
  constructor(private readonly engine: LearningEngineService) {}

  /** Son değerlendirme; henüz yapılmadıysa data null */
  @ApiData(LearningProfileDto) @Get('learning-profile')
  profile(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.profile(a.userId, id);
  }

  /** Bugünün planı; henüz oluşturulmadıysa data null */
  @ApiData(LearningPlanDto) @Get('learning-plan')
  plan(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.plan(a.userId, id);
  }

  /** Bugünden başlayan yedi gün; bugünden sonrası öngörüdür */
  @ApiData(PlannedDayDto, { list: true }) @Get('learning-plan/weekly')
  week(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.week(a.userId, id);
  }

  /** Bugünün planını oluşturur; varsa aynısını verir */
  @HttpCode(200) @ApiData(LearningPlanDto) @Post('learning-plan/generate')
  generate(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.generate(a.userId, id);
  }

  /** Ölçümleri yeniden değerlendirir; senkronizasyondan sonra çağrılır */
  @HttpCode(200) @ApiData(LearningProfileDto) @Post('learning-engine/evaluate')
  evaluate(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.evaluate(a.userId, id);
  }

  /** Karar geçmişi, yeniden eskiye */
  @ApiData(DecisionDto, { paged: true }) @Get('learning-engine/decisions')
  decisions(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string, @Query() q: PageQuery) {
    return this.engine.decisions(a.userId, id, q);
  }

  /** Sıradaki çalışma ve açıklamalar; plan yoksa data null */
  @ApiData(RecommendationsDto) @Get('learning-engine/recommendations')
  recommendations(@CurrentAuth() a: Auth, @Param('learnerId', ParseUUIDPipe) id: string) {
    return this.engine.recommendations(a.userId, id);
  }
}
