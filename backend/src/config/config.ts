import 'dotenv/config';

function required(name: string): string {
  const v = process.env[name];
  if (!v) throw new Error(`${name} tanımlı değil (.env.example dosyasına bakın)`);
  return v;
}
const list = (name: string) => (process.env[name] ?? '').split(',').map((s) => s.trim()).filter(Boolean);

const production = process.env.NODE_ENV === 'production';

export const config = {
  production,
  port: Number(process.env.PORT ?? 3000),
  redisUrl: required('REDIS_URL'),
  jwtSecret: required('JWT_SECRET'),
  trustProxy: Number(process.env.TRUST_PROXY ?? 0),
  smtpUrl: production ? required('SMTP_URL') : process.env.SMTP_URL,
  mailFrom: process.env.MAIL_FROM ?? 'OdakOkur <noreply@example.com>',
  googleClientIds: list('GOOGLE_CLIENT_IDS'),
  appleClientIds: list('APPLE_CLIENT_IDS'),
};
if (config.jwtSecret.length < 32) throw new Error('JWT_SECRET en az 32 karakter olmalı');

/** Veli onay metninin geçerli sürümü. Metin değişince artırılır; eski onaylar geçersiz kalır. */
export const CONSENT_VERSION = '2026-12-taslak';
