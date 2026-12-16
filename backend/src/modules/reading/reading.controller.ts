import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, ApiIdempotent, Auth, CurrentAuth, IdempotencyKey } from '../../common/http';
import { SessionQuery } from '../../common/session';
import { CreateReadingDto, ReadingDto, ReadingService } from './reading.service';

@ApiTags('reading')
@ApiBearerAuth()
@Controller('reading/sessions')
export class ReadingController {
  constructor(private readonly reading: ReadingService) {}

  /** Okumayı kaydeder; hızı ve anlamayı sunucu hesaplar */
  @ApiIdempotent() @ApiData(ReadingDto, { status: 201 }) @Post()
  create(@CurrentAuth() a: Auth, @IdempotencyKey() key: string, @Body() d: CreateReadingDto) {
    return this.reading.create(a.userId, key, d);
  }

  /** Profilin okumaları, yeniden eskiye */
  @ApiData(ReadingDto, { paged: true }) @Get()
  list(@CurrentAuth() a: Auth, @Query() q: SessionQuery) {
    return this.reading.list(a.userId, q);
  }

  /** Tek okuma */
  @ApiData(ReadingDto) @Get(':id')
  get(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string) {
    return this.reading.get(a.userId, id);
  }
}
