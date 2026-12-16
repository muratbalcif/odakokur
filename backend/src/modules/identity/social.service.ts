import { Injectable } from '@nestjs/common';
import { createHash } from 'crypto';
import { createRemoteJWKSet, errors, jwtVerify, JWTVerifyGetKey } from 'jose';
import { config } from '../../config/config';
import { AppError } from '../../common/errors';

export type Provider = 'google' | 'apple';
export interface SocialIdentity {
  subject: string;
  email: string;
}

/** Kimlik belirtecini sağlayıcının açık anahtarıyla doğrular; istemcinin yazdığı e-posta kullanılmaz. */
@Injectable()
export class SocialService {
  protected readonly providers: Record<Provider, { issuer: string[]; audience: string[]; keys: JWTVerifyGetKey }> = {
    google: {
      issuer: ['https://accounts.google.com', 'accounts.google.com'],
      audience: config.googleClientIds,
      keys: createRemoteJWKSet(new URL('https://www.googleapis.com/oauth2/v3/certs')),
    },
    apple: {
      issuer: ['https://appleid.apple.com'],
      audience: config.appleClientIds,
      keys: createRemoteJWKSet(new URL('https://appleid.apple.com/auth/keys')),
    },
  };

  async verify(provider: Provider, token: string, nonce?: string): Promise<SocialIdentity> {
    const p = this.providers[provider];
    if (!p.audience.length) throw new AppError('PROVIDER_NOT_CONFIGURED');
    try {
      const { payload } = await jwtVerify(token, p.keys, { issuer: p.issuer, audience: p.audience, algorithms: ['RS256'], requiredClaims: ['exp', 'sub'] });
      // Uygulama Apple'a nonce'un SHA-256 özetini, bize kendisini gönderir.
      const nonceOk = provider !== 'apple' || (nonce && payload.nonce === createHash('sha256').update(nonce).digest('hex'));
      const verified = payload.email_verified === true || payload.email_verified === 'true';
      if (!nonceOk || !verified || typeof payload.email !== 'string') throw new AppError('INVALID_CREDENTIALS');
      return { subject: payload.sub!, email: payload.email.toLowerCase() };
    } catch (e) {
      // Anahtar sunucusuna ulaşılamaması kullanıcının hatası değildir.
      if (e instanceof AppError || !(e instanceof errors.JOSEError) || e instanceof errors.JWKSTimeout) throw e;
      throw new AppError('INVALID_CREDENTIALS');
    }
  }
}
