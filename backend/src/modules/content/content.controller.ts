import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData } from '../../common/http';
import { ContentDto, ContentItemDto, ContentQuery, ContentService, LevelDto, QuestionDto, VersionQuery } from './content.service';

@ApiTags('content')
@ApiBearerAuth()
@Controller('content')
export class ContentController {
  constructor(private readonly content: ContentService) {}

  /** Yayımlanmış içerikler; metin gövdesi tek içerik ucundadır */
  @ApiData(ContentItemDto, { paged: true }) @Get()
  list(@Query() q: ContentQuery) {
    return this.content.list(q);
  }

  /** Düzeyler ve içerik sayıları */
  @ApiData(LevelDto, { list: true }) @Get('levels')
  levels() {
    return this.content.levels();
  }

  /** Metin, kelimeler ve sıralama cümleleri */
  @ApiData(ContentDto) @Get(':id')
  get(@Param('id', ParseUUIDPipe) id: string, @Query() q: VersionQuery) {
    return this.content.get(id, q.version);
  }

  /** Anlama soruları; doğru şık verilmez, cevapları sunucu değerlendirir */
  @ApiData(QuestionDto, { list: true }) @Get(':id/questions')
  async questions(@Param('id', ParseUUIDPipe) id: string, @Query() q: VersionQuery): Promise<QuestionDto[]> {
    return (await this.content.version(id, q.version)).questions.map(({ position, prompt, options }) => ({ position, prompt, options }));
  }
}
