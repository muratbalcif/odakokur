// Testler yalnızca kendi veritabanını kullanır; .env içindeki adresler ezilir.
process.env.NODE_ENV = 'test';
process.env.LOG_LEVEL = 'silent';
process.env.TEST_DB = 'odakokur_test';
process.env.TEST_ADMIN_URL ??= 'postgresql://odakokur:yerel@127.0.0.1:5433/postgres';
process.env.DATABASE_URL = process.env.TEST_ADMIN_URL.replace(/\/postgres$/, `/${process.env.TEST_DB}`);
process.env.REDIS_URL = process.env.TEST_REDIS_URL ?? 'redis://127.0.0.1:6380/1';
process.env.JWT_SECRET = 'yalnizca-testlerde-kullanilan-anahtar';
process.env.SMTP_URL = '';
process.env.GOOGLE_CLIENT_IDS = 'google-test';
process.env.APPLE_CLIENT_IDS = 'apple-test';
