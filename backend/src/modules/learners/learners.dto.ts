import { ApiProperty } from '@nestjs/swagger';
import { AgeBand, ConsentAction, ProfileType } from '@prisma/client';
import { Transform } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, IsString, IsUUID, Length, Matches, Max, Min, ValidateIf } from 'class-validator';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);
/** Yalnızca gönderilmeyen alan atlanır; null geçersizdir. */
const IfSent = () => ValidateIf((_, v) => v !== undefined);

export class UpdateLearnerDto {
  /** Takma ad; gerçek ad istenmez */
  @IfSent() @Transform(trim) @IsString() @Length(1, 20)
  nickname?: string;

  @IfSent() @IsEnum(AgeBand) @ApiProperty({ enum: AgeBand, enumName: 'AgeBand' })
  ageBand?: AgeBand;

  @IfSent() @IsInt() @Min(5) @Max(60)
  goalMinutes?: number;

  @IfSent() @Matches(/^[a-z0-9-]{1,30}$/)
  avatar?: string;
}
export class CreateLearnerDto {
  /** Cihazda üretilir; yeniden denemede ikinci profil oluşmaz */
  @IsUUID()
  id: string;

  @IsEnum(ProfileType) @ApiProperty({ enum: ProfileType, enumName: 'ProfileType' })
  profileType: ProfileType;

  /** Takma ad; gerçek ad istenmez */
  @Transform(trim) @IsString() @Length(1, 20)
  nickname: string;

  @IsEnum(AgeBand) @ApiProperty({ enum: AgeBand, enumName: 'AgeBand' })
  ageBand: AgeBand;

  @IsOptional() @IsInt() @Min(5) @Max(60)
  goalMinutes?: number;

  @IsOptional() @Matches(/^[a-z0-9-]{1,30}$/)
  avatar?: string;

  /** Çocuk profilinde zorunlu: velinin onayladığı metnin sürümü */
  @IsOptional() @IsString()
  consentVersion?: string;
}
export class ConsentDto {
  /** WITHDRAWN, profilin sunucudaki bütün çalışma kayıtlarını da siler */
  @IsEnum(ConsentAction) @ApiProperty({ enum: ConsentAction, enumName: 'ConsentAction' })
  action: ConsentAction;

  @IsString() @Length(1, 40)
  textVersion: string;
}
export class LearnerDto {
  id: string;
  @ApiProperty({ enum: ProfileType, enumName: 'ProfileType' })
  profileType: ProfileType;
  nickname: string;
  @ApiProperty({ enum: AgeBand, enumName: 'AgeBand' })
  ageBand: AgeBand;
  avatar: string | null;
  goalMinutes: number;
  /** İçerik düzeyi, 1–3 */
  readingLevel: number;
  /** Yetişkinin kendi profilinde her zaman true */
  consentActive: boolean;
}
