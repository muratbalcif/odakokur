import { Injectable } from '@nestjs/common';
import { ApiProperty } from '@nestjs/swagger';
import { ContentType, Prisma } from '@prisma/client';
import { Type } from 'class-transformer';
import { IsEnum, IsIn, IsInt, IsOptional, Max, Min } from 'class-validator';
import { AppError } from '../../common/errors';
import { Page, PageQuery, paging } from '../../common/http';
import { Db, PrismaService } from '../../database/prisma.service';


export class ContentQuery extends PageQuery {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(3)
  level?: number;

  @IsOptional() @IsEnum(ContentType) @ApiProperty({ enum: ContentType, enumName: 'ContentType', required: false })
  type?: ContentType;

  @IsOptional() @IsIn(['level', '-level'])
  sort?: 'level' | '-level';
}

export class VersionQuery {
  /** Boşsa en yeni yayımlanmış sürüm */
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(1_000_000)
  version?: number;
}

export class ContentItemDto {
  id: string;
  /** Uygulamadaki metin kimliğinin sürümsüz hâli, ör. "tohum" */
  slug: string;
  @ApiProperty({ enum: ContentType, enumName: 'ContentType' })
  type: ContentType;
  level: number;
  ageMin: number;
  ageMax: number | null;
  /** Öğrenme dünyasındaki bölge sırası; haritada yoksa null */
  region: number | null;
  version: number;
  title: string;
  wordCount: number;
  estimatedMinutes: number;
}

export class ContentDto extends ContentItemDto {
  text: string;
  /** Kelime → anlam */
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  words: Record<string, string>;
  /** Doğru sırasıyla cümleler */
  ordering: string[];
}

export class LevelDto {
  level: number;
  ageMin: number;
  ageMax: number | null;
  count: number;
}

export class QuestionDto {
  position: number;
  prompt: string;
  options: string[];
}

const published = { publishedAt: { not: null } } as const;

type Row = Prisma.ContentVersionGetPayload<{ include: { content: true } }>;

const item = ({ content: c, ...v }: Row): ContentItemDto => ({
  id: c.id,
  slug: c.slug,
  type: c.type,
  level: c.level,
  ageMin: c.ageMin,
  ageMax: c.ageMax,
  region: c.region,
  version: v.version,
  title: v.title,
  wordCount: v.wordCount,
  estimatedMinutes: Math.ceil(v.wordCount / 100),
});

@Injectable()
export class ContentService {
  constructor(private readonly db: PrismaService) {}

  async list(q: ContentQuery) {
    const where: Prisma.ContentWhereInput = { level: q.level, type: q.type, versions: { some: published } };
    const [rows, total] = await this.db.$transaction([
      this.db.content.findMany({
        where,
        orderBy: [{ level: q.sort === '-level' ? 'desc' : 'asc' }, { region: { sort: 'asc', nulls: 'last' } }, { slug: 'asc' }],
        include: { versions: { where: published, orderBy: { version: 'desc' }, take: 1 } },
        ...paging(q),
      }),
      this.db.content.count({ where }),
    ]);
    return new Page(rows.map(({ versions, ...content }) => item({ ...versions[0], content })), { page: q.page, limit: q.limit, total });
  }

  async levels(): Promise<LevelDto[]> {
    const g = await this.db.content.groupBy({ by: ['level', 'ageMin', 'ageMax'], where: { versions: { some: published } }, _count: true, orderBy: { level: 'asc' } });
    return g.map(({ _count, ...l }) => ({ ...l, count: _count }));
  }

  /** Sürüm verilmezse en yenisi; yayımlanmamış sürüm yokmuş gibi davranır. */
  async version(contentId: string, version?: number, db: Db = this.db) {
    const v = await db.contentVersion.findFirst({
      where: { contentId, version, ...published },
      orderBy: { version: 'desc' },
      include: { content: true, questions: { orderBy: { position: 'asc' } } },
    });
    if (!v) throw new AppError('NOT_FOUND', ['İçerik bulunamadı']);
    return v;
  }

  async get(id: string, version?: number): Promise<ContentDto> {
    const v = await this.version(id, version);
    return { ...item(v), text: v.text, words: v.words as Record<string, string>, ordering: v.ordering as string[] };
  }
}
