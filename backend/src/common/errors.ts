import { ArgumentsHost, Catch, ExceptionFilter, HttpException, Logger } from '@nestjs/common';
import type { Request, Response } from 'express';

const errors = {
  INVALID_REQUEST: [400, 'İstek geçersiz.'],
  INVALID_CODE: [400, 'Kod yanlış veya süresi dolmuş.'],
  UNAUTHENTICATED: [401, 'Giriş gerekli.'],
  INVALID_CREDENTIALS: [401, 'E-posta veya şifre hatalı.'],
  FORBIDDEN: [403, 'Bu kayda erişim yok.'],
  EMAIL_NOT_VERIFIED: [403, 'E-posta adresi doğrulanmamış.'],
  REAUTH_REQUIRED: [403, 'Bu işlem için yeniden giriş yapılmalı.'],
  CONSENT_REQUIRED: [403, 'Bu profil için veli onayı gerekiyor.'],
  NOT_FOUND: [404, 'Kayıt bulunamadı.'],
  EMAIL_TAKEN: [409, 'Bu e-posta zaten kayıtlı.'],
  ACCOUNT_EXISTS: [409, 'Bu e-posta başka bir giriş yöntemiyle kayıtlı.'],
  SELF_PROFILE_EXISTS: [409, 'Hesabın kendi profili zaten var.'],
  CONSENT_VERSION_OUTDATED: [409, 'Onay metninin güncel sürümü gösterilmeli.'],
  IDEMPOTENCY_CONFLICT: [409, 'Aynı anahtar farklı bir kayıtla kullanılmış.'],
  RATE_LIMITED: [429, 'Çok fazla istek. Biraz sonra yeniden deneyin.'],
  PROVIDER_NOT_CONFIGURED: [503, 'Bu giriş yöntemi henüz açık değil.'],
  INTERNAL: [500, 'Beklenmeyen bir hata oluştu.'],
} as const;
export type ErrorCode = keyof typeof errors;
export const errorCodes = Object.keys(errors) as ErrorCode[];

export class AppError extends HttpException {
  constructor(
    readonly code: ErrorCode,
    readonly details?: string[],
  ) {
    super(errors[code][1], errors[code][0]);
  }
}

const byStatus: Record<number, ErrorCode> = { 401: 'UNAUTHENTICATED', 403: 'FORBIDDEN', 404: 'NOT_FOUND', 429: 'RATE_LIMITED' };

@Catch()
export class ErrorFilter implements ExceptionFilter {
  private readonly log = new Logger('Error');

  catch(e: unknown, host: ArgumentsHost) {
    const req = host.switchToHttp().getRequest<Request>();
    const res = host.switchToHttp().getResponse<Response>();
    // Gövde ayrıştırma hataları HttpException değildir ama 4xx durum taşır.
    const status = e instanceof HttpException ? e.getStatus() : Number((e as { status?: number })?.status ?? 500);
    const known = e instanceof AppError ? e : new AppError(status >= 500 ? 'INTERNAL' : (byStatus[status] ?? 'INVALID_REQUEST'));
    if (known.code === 'INTERNAL') {
      // Prisma mesajı sorgu değerlerini içerebilir; yalnızca tür, kod ve yığın satırları yazılır.
      const x = e as { name?: string; code?: string; stack?: string };
      const at = x?.stack?.split('\n').filter((l) => /^\s+at /.test(l)).slice(0, 8).join('\n');
      this.log.error(`${x?.name ?? typeof e} ${x?.code ?? ''} requestId=${String(req.id)}\n${at ?? ''}`);
    }
    res.status(known.getStatus()).json({
      success: false,
      error: { code: known.code, message: known.message, requestId: String(req.id), ...(known.details && { details: known.details }) },
    });
  }
}
