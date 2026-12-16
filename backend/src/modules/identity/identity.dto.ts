import { Transform } from 'class-transformer';
import { IsEmail, IsOptional, IsString, Length, Matches, MaxLength } from 'class-validator';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

export class EmailDto {
  @Transform(({ value }) => (typeof value === 'string' ? value.trim().toLowerCase() : value))
  @IsEmail() @MaxLength(254)
  email: string;
}
export class RegisterDto extends EmailDto {
  @IsString() @Length(10, 128)
  password: string;

  @IsOptional() @Transform(trim) @IsString() @Length(1, 60)
  firstName?: string;

  @IsOptional() @Transform(trim) @IsString() @Length(1, 60)
  lastName?: string;
}
class DeviceDto {
  /** Oturum listesinde görünür, ör. "iPhone 17" */
  @IsOptional() @IsString() @MaxLength(60)
  deviceName?: string;
}
export class LoginDto extends EmailDto {
  @IsString() @Length(1, 128)
  password: string;

  @IsOptional() @IsString() @MaxLength(60)
  deviceName?: string;
}
export class VerifyEmailDto extends EmailDto {
  @Matches(/^\d{6}$/)
  code: string;

  @IsOptional() @IsString() @MaxLength(60)
  deviceName?: string;
}
export class ResetPasswordDto extends EmailDto {
  @Matches(/^\d{6}$/)
  code: string;

  @IsString() @Length(10, 128)
  newPassword: string;
}
export class ChangePasswordDto {
  @IsString() @Length(1, 128)
  currentPassword: string;

  @IsString() @Length(10, 128)
  newPassword: string;
}
export class RefreshDto {
  @IsString() @MaxLength(200)
  refreshToken: string;
}
export class GoogleDto extends DeviceDto {
  @IsString() @MaxLength(5000)
  idToken: string;
}
export class AppleDto extends GoogleDto {
  /** Apple'a SHA-256 özeti gönderilen rastgele değerin kendisi */
  @IsString() @Length(16, 200)
  nonce: string;
}

export class TokensDto {
  accessToken: string;
  refreshToken: string;
  expiresInSec: number;
}
export class SessionDto {
  id: string;
  deviceName: string | null;
  lastUsedAt: Date;
  current: boolean;
}
