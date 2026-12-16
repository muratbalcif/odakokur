import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { AppError } from '../../common/errors';
import { ApiData, ApiIdempotent, Auth, CurrentAuth, IdempotencyKey } from '../../common/http';
import { SessionQuery } from '../../common/session';
import { CreateExerciseSessionDto, ExerciseDto, ExerciseSessionDto, ExercisesService } from './exercises.service';

@ApiTags('exercises')
@ApiBearerAuth()
@Controller('exercises')
export class ExercisesController {
  constructor(private readonly exercises: ExercisesService) {}

  /** Egzersizler ve geçerli kuralları */
  @ApiData(ExerciseDto, { list: true }) @Get()
  list() {
    return this.exercises.list();
  }

  /** Biten egzersizi kaydeder; yıldızı sunucu hesaplar */
  @ApiIdempotent() @ApiData(ExerciseSessionDto, { status: 201 }) @Post('sessions')
  create(@CurrentAuth() a: Auth, @IdempotencyKey() key: string, @Body() d: CreateExerciseSessionDto) {
    return this.exercises.create(a.userId, key, d);
  }

  /** Profilin egzersiz kayıtları, yeniden eskiye */
  @ApiData(ExerciseSessionDto, { paged: true }) @Get('sessions')
  sessions(@CurrentAuth() a: Auth, @Query() q: SessionQuery) {
    return this.exercises.sessions(a.userId, q);
  }

  /** Tek egzersiz */
  @ApiData(ExerciseDto) @Get(':id')
  async get(@Param('id', ParseUUIDPipe) id: string) {
    const [e] = await this.exercises.list(id);
    if (!e) throw new AppError('NOT_FOUND');
    return e;
  }
}
