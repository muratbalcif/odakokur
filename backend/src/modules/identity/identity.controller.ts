import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth, Public } from '../../common/http';
import { RateLimit } from '../../common/rate-limit';
import { AppleDto, ChangePasswordDto, EmailDto, GoogleDto, LoginDto, RefreshDto, RegisterDto, ResetPasswordDto, SessionDto, TokensDto, VerifyEmailDto } from './identity.dto';
import { IdentityService } from './identity.service';

const SEND = { max: 20, windowSec: 900, perEmail: 3 };
const TRY = { max: 60, windowSec: 900, perEmail: 10 };

@ApiTags('auth')
@Controller('auth')
export class IdentityController {
  constructor(private readonly identity: IdentityService) {}

  /** Hesap açar ve e-postaya doğrulama kodu gönderir */
  @Public() @RateLimit(SEND) @Post('register')
  async register(@Body() d: RegisterDto) {
    await this.identity.register(d);
  }

  /** Kodu yeniden gönderir; e-postanın kayıtlı olup olmadığını belli etmez */
  @Public() @RateLimit(SEND) @HttpCode(202) @Post('resend-verification')
  async resend(@Body() d: EmailDto) {
    await this.identity.resendVerification(d.email);
  }

  /** Kodu doğrular ve oturum açar */
  @Public() @RateLimit(TRY) @HttpCode(200) @ApiData(TokensDto) @Post('verify-email')
  verify(@Body() d: VerifyEmailDto) {
    return this.identity.verifyEmail(d);
  }

  /** E-posta ve şifreyle giriş */
  @Public() @RateLimit(TRY) @HttpCode(200) @ApiData(TokensDto) @Post('login')
  login(@Body() d: LoginDto) {
    return this.identity.login(d);
  }

  /** Google ile giriş */
  @Public() @RateLimit({ max: 60, windowSec: 900 }) @HttpCode(200) @ApiData(TokensDto) @Post('google')
  google(@Body() d: GoogleDto) {
    return this.identity.socialLogin('google', d.idToken, undefined, d.deviceName);
  }

  /** Apple ile giriş */
  @Public() @RateLimit({ max: 60, windowSec: 900 }) @HttpCode(200) @ApiData(TokensDto) @Post('apple')
  apple(@Body() d: AppleDto) {
    return this.identity.socialLogin('apple', d.idToken, d.nonce, d.deviceName);
  }

  /** Belirteçleri yeniler; eski yenileme belirteci geçersiz olur */
  @Public() @RateLimit({ max: 300, windowSec: 900 }) @HttpCode(200) @ApiData(TokensDto) @Post('refresh')
  refresh(@Body() d: RefreshDto) {
    return this.identity.refresh(d.refreshToken);
  }

  /** Sıfırlama kodu gönderir; e-postanın kayıtlı olup olmadığını belli etmez */
  @Public() @RateLimit(SEND) @HttpCode(202) @Post('forgot-password')
  async forgot(@Body() d: EmailDto) {
    await this.identity.forgotPassword(d.email);
  }

  /** Yeni şifre koyar ve bütün oturumları kapatır */
  @Public() @RateLimit(TRY) @HttpCode(204) @Post('reset-password')
  async reset(@Body() d: ResetPasswordDto) {
    await this.identity.resetPassword(d);
  }

  /** Şifreyi değiştirir ve diğer oturumları kapatır */
  @ApiBearerAuth() @RateLimit({ max: 20, windowSec: 900 }) @HttpCode(204) @Post('change-password')
  async change(@CurrentAuth() a: Auth, @Body() d: ChangePasswordDto) {
    await this.identity.changePassword(a, d.currentPassword, d.newPassword);
  }

  /** Bu oturumu kapatır */
  @ApiBearerAuth() @HttpCode(204) @Post('logout')
  async logout(@CurrentAuth() a: Auth) {
    await this.identity.closeSession(a, a.sessionId);
  }

  /** Aktif oturumlar */
  @ApiBearerAuth() @ApiData(SessionDto, { list: true }) @Get('sessions')
  sessions(@CurrentAuth() a: Auth) {
    return this.identity.sessions(a);
  }

  /** Seçilen oturumu kapatır */
  @ApiBearerAuth() @HttpCode(204) @Delete('sessions/:id')
  async close(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string) {
    await this.identity.closeSession(a, id);
  }
}
