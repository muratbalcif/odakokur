import { ApiProperty } from '@nestjs/swagger';
import { Area, areas, Status, Task, Trend } from './types';

const statuses = ['INSUFFICIENT_DATA', 'LOW', 'ON_TARGET', 'HIGH'];
const trends = ['UP', 'STABLE', 'DOWN'];

export class ReadingMetricsDto {
  samples: number;
  /** Son okumaların ortalaması; veri azsa veya 6–8 yaşta null */
  wpm: number | null;
  @ApiProperty({ enum: trends, nullable: true })
  trend: Trend | null;
}
export class ComprehensionMetricsDto {
  samples: number;
  average: number | null;
  @ApiProperty({ enum: trends, nullable: true })
  trend: Trend | null;
  @ApiProperty({ enum: statuses })
  status: Status;
}
export class GameMetricsDto {
  samples: number;
  /** 1–3 yıldız ortalaması; doğruluk yüzdesi değildir */
  averageStars: number | null;
  @ApiProperty({ enum: statuses })
  status: Status;
}
export class ConsistencyMetricsDto {
  /** Son 14 gündeki çalışma günü */
  activeDays: number;
  daysSinceLast: number | null;
  goalRate: number | null;
  @ApiProperty({ enum: ['NEW', 'RETURNING', 'REGULAR', 'IRREGULAR'] })
  status: string;
}
export class LearningProfileDto {
  /** Önerilen metin düzeyi, 1–3 */
  level: number;
  reading: ReadingMetricsDto;
  comprehension: ComprehensionMetricsDto;
  attention: GameMetricsDto;
  memory: GameMetricsDto;
  consistency: ConsistencyMetricsDto;
  strengths: string[];
  focusAreas: string[];
  dailyGoalMinutes: number;
  weeklyGoalMinutes: number;
  /** Kullanıcıya gösterilecek sabit cümleler, önem sırasıyla */
  messages: string[];
  rulesetVersion: string;
  evaluatedAt: Date;
}
export class PlanTaskDto implements Task {
  @ApiProperty({ enum: areas })
  area: Area;
  /** Okumada null */
  exerciseCode: string | null;
  contentId: string | null;
  contentTitle: string | null;
  stage: number | null;
  /** Yalnızca tempolu okumada */
  targetWpm: number | null;
  minutes: number;
  ruleCode: string;
  reason: string;
}
export class TodayTaskDto extends PlanTaskDto {
  /** Bugün senkronlanan oturumlardan hesaplanır */
  done: boolean;
}
export class LearningPlanDto {
  id: string;
  day: string;
  targetMinutes: number;
  tasks: TodayTaskDto[];
  messages: string[];
  rulesetVersion: string;
}
export class PlannedDayDto {
  day: string;
  minutes: number;
  tasks: PlanTaskDto[];
}
export class RecommendationsDto {
  /** Bugünkü planın ilk tamamlanmamış adımı; plan bittiyse null */
  next: TodayTaskDto | null;
  messages: string[];
}
export class DecisionDto {
  id: string;
  @ApiProperty({ enum: ['RULE', 'LEVEL_CHANGE', 'EXERCISE_SELECTION'] })
  type: string;
  selected: string | null;
  reason: string;
  ruleCode: string;
  ruleVersion: string;
  @ApiProperty({ type: 'object', additionalProperties: true })
  input: unknown;
  createdAt: Date;
}
