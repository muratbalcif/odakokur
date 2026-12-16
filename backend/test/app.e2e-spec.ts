import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { createHash, randomUUID } from 'crypto';
import { exportJWK, generateKeyPair, KeyLike, SignJWT, createLocalJWKSet } from 'jose';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { RedisService } from '../src/cache/redis.service';
import { CONSENT_VERSION } from '../src/config/config';
import { PrismaService } from '../src/database/prisma.service';
import { MailService } from '../src/modules/identity/mail.service';
import { SocialService } from '../src/modules/identity/social.service';
import { setup } from '../src/setup';

let app: NestExpressApplication;
let db: PrismaService;
let signKey: KeyLike;
const codes = new Map<string, string>();
const PASSWORD = 'dogru-at-pil-zimba';

beforeAll(async () => {
  const m = await Test.createTestingModule({ imports: [AppModule] })
    .overrideProvider(MailService)
    .useValue({ send: (to: string, _: string, text: string) => codes.set(to, /\d{6}/.exec(text)![0]) })
    .compile();
  app = setup(m.createNestApplication<NestExpressApplication>({ logger: false }));
  await app.init();
  db = app.get(PrismaService);
  const { publicKey, privateKey } = await generateKeyPair('RS256');
  signKey = privateKey;
  const keys = createLocalJWKSet({ keys: [{ ...(await exportJWK(publicKey)), alg: 'RS256' }] });
  const social = app.get(SocialService) as unknown as { providers: Record<string, { keys: unknown }> };
  social.providers.google.keys = social.providers.apple.keys = keys;
});
afterAll(() => app.close());
// İstek sınırları testler arasında birikmesin.
beforeEach(() => app.get(RedisService).flushdb());

type Method = 'get' | 'post' | 'patch' | 'delete';
const call = (method: Method, path: string, token?: string, body?: object, headers: Record<string, string> = {}) => {
  const r = request(app.getHttpServer())[method](`/api/v1${path}`).set(headers);
  if (token) void r.set('Authorization', `Bearer ${token}`);
  return body ? r.send(body) : r;
};
const mailOf = () => `${randomUUID()}@example.com`;

async function signUp(email = mailOf()) {
  await call('post', '/auth/register', undefined, { email, password: PASSWORD }).expect(201);
  const r = await call('post', '/auth/verify-email', undefined, { email, code: codes.get(email) }).expect(200);
  return { email, ...(r.body.data as { accessToken: string; refreshToken: string }) };
}
async function child(token: string, over: object = {}) {
  const body = { id: randomUUID(), profileType: 'CHILD', nickname: 'Tilki', ageBand: 'AGE_9_12', consentVersion: CONSENT_VERSION, ...over };
  return (await call('post', '/learners', token, body).expect(201)).body.data.id as string;
}
async function text(token: string, level = 2, n = 0) {
  return (await call('get', `/content?level=${level}`, token).expect(200)).body.data[n] as { id: string; version: number; wordCount: number };
}
const at = (minutesAgo: number, minutes = 2) => {
  const end = Date.now() - minutesAgo * 60_000;
  return { startedAt: new Date(end - minutes * 60_000).toISOString(), completedAt: new Date(end).toISOString(), activeMs: minutes * 60_000 };
};
async function rightAnswers(contentId: string) {
  return (await db.contentQuestion.findMany({ where: { contentVersion: { contentId } }, orderBy: { position: 'asc' } })).map((q) => q.answer);
}
async function exercise(token: string, code: string) {
  const l = (await call('get', '/exercises', token).expect(200)).body.data as { id: string; code: string; version: number }[];
  const e = l.find((x) => x.code === code)!;
  return { exerciseId: e.id, exerciseVersion: e.version };
}
const key = () => ({ 'Idempotency-Key': randomUUID() });
const code = (c: string) => (r: request.Response) => expect(r.body).toMatchObject({ success: false, error: { code: c, requestId: expect.any(String) } });

describe('kimlik', () => {
  test('kayıt, doğrulama, giriş; aynı e-posta engellenir', async () => {
    const email = mailOf();
    await call('post', '/auth/register', undefined, { email, password: PASSWORD }).expect(201);
    await call('post', '/auth/register', undefined, { email: email.toUpperCase(), password: PASSWORD }).expect(409).expect(code('EMAIL_TAKEN'));
    await call('post', '/auth/login', undefined, { email, password: PASSWORD }).expect(403).expect(code('EMAIL_NOT_VERIFIED'));
    const wrong = codes.get(email) === '000000' ? '111111' : '000000';
    await call('post', '/auth/verify-email', undefined, { email, code: wrong }).expect(400).expect(code('INVALID_CODE'));
    await call('post', '/auth/verify-email', undefined, { email, code: codes.get(email) }).expect(200);
    await call('post', '/auth/verify-email', undefined, { email, code: codes.get(email) }).expect(400);
    const r = await call('post', '/auth/login', undefined, { email, password: PASSWORD }).expect(200);
    const payload = JSON.parse(Buffer.from(r.body.data.accessToken.split('.')[1], 'base64url').toString());
    expect(Object.keys(payload).sort()).toEqual(['exp', 'iat', 'sessionId', 'sub', 'type']);
    const u = await db.user.findUniqueOrThrow({ where: { email }, include: { sessions: true } });
    expect(u.passwordHash).toMatch(/^\$argon2id\$/);
    expect(JSON.stringify(u.sessions)).not.toContain(r.body.data.refreshToken.split('.')[1]);
  });

  test('yanlış şifre ve kayıtsız e-posta aynı yanıtı verir', async () => {
    const { email } = await signUp();
    const a = await call('post', '/auth/login', undefined, { email, password: 'yanlis' }).expect(401);
    const b = await call('post', '/auth/login', undefined, { email: mailOf(), password: 'yanlis' }).expect(401);
    expect({ ...a.body.error, requestId: 0 }).toEqual({ ...b.body.error, requestId: 0 });
    await call('post', '/auth/forgot-password', undefined, { email: mailOf() }).expect(202);
  });

  test('beş yanlış denemeden sonra doğru kod da geçmez', async () => {
    const email = mailOf();
    await call('post', '/auth/register', undefined, { email, password: PASSWORD }).expect(201);
    const wrong = codes.get(email) === '000000' ? '111111' : '000000';
    await Promise.all(Array.from({ length: 5 }, () => call('post', '/auth/verify-email', undefined, { email, code: wrong }).expect(400)));
    await call('post', '/auth/verify-email', undefined, { email, code: codes.get(email) }).expect(400).expect(code('INVALID_CODE'));
  });

  test('yenileme belirteci döner; kısa süre sonra yeniden kullanılırsa oturum kapanır', async () => {
    const u = await signUp();
    const next = (await call('post', '/auth/refresh', undefined, { refreshToken: u.refreshToken }).expect(200)).body.data;
    expect(next.refreshToken).not.toBe(u.refreshToken);
    // Yanıt yolda kaybolduysa hemen yeniden denenebilir.
    const retry = (await call('post', '/auth/refresh', undefined, { refreshToken: u.refreshToken }).expect(200)).body.data;
    await call('get', '/users/me', retry.accessToken).expect(200);
    await db.authSession.updateMany({ where: { id: u.refreshToken.split('.')[0] }, data: { rotatedAt: new Date(Date.now() - 60_000) } });
    await call('post', '/auth/refresh', undefined, { refreshToken: u.refreshToken }).expect(401);
    await call('post', '/auth/refresh', undefined, { refreshToken: retry.refreshToken }).expect(401);
    await call('get', '/users/me', retry.accessToken).expect(401);
  });

  test('çıkış ve oturum kapatma', async () => {
    const a = await signUp();
    const b = (await call('post', '/auth/login', undefined, { email: a.email, password: PASSWORD, deviceName: 'Tablet' }).expect(200)).body.data;
    const list = (await call('get', '/auth/sessions', a.accessToken).expect(200)).body.data as { id: string; current: boolean; deviceName: string }[];
    expect(list).toHaveLength(2);
    const other = list.find((s) => !s.current)!;
    expect(other.deviceName).toBe('Tablet');
    const stranger = await signUp();
    await call('delete', `/auth/sessions/${other.id}`, stranger.accessToken).expect(404);
    await call('delete', `/auth/sessions/${other.id}`, a.accessToken).expect(204);
    await call('post', '/auth/refresh', undefined, { refreshToken: b.refreshToken }).expect(401);
    await call('post', '/auth/logout', a.accessToken).expect(204);
    await call('post', '/auth/refresh', undefined, { refreshToken: a.refreshToken }).expect(401);
    await call('get', '/users/me', a.accessToken).expect(401);
  });

  test('şifre sıfırlama ve değiştirme diğer oturumları kapatır', async () => {
    const u = await signUp();
    await call('post', '/auth/forgot-password', undefined, { email: u.email }).expect(202);
    await call('post', '/auth/reset-password', undefined, { email: u.email, code: codes.get(u.email), newPassword: 'yepyeni-bir-sifre' }).expect(204);
    await call('get', '/users/me', u.accessToken).expect(401);
    await call('post', '/auth/login', undefined, { email: u.email, password: PASSWORD }).expect(401);
    const login = () => call('post', '/auth/login', undefined, { email: u.email, password: 'yepyeni-bir-sifre' }).expect(200);
    const [a, b] = [(await login()).body.data, (await login()).body.data];
    await call('post', '/auth/change-password', a.accessToken, { currentPassword: 'yanlis', newPassword: 'bir-baska-sifre' }).expect(401);
    await call('post', '/auth/change-password', a.accessToken, { currentPassword: 'yepyeni-bir-sifre', newPassword: 'bir-baska-sifre' }).expect(204);
    await call('get', '/users/me', a.accessToken).expect(200);
    await call('get', '/users/me', b.accessToken).expect(401);
  });

  test('Google ve Apple belirteci doğrulanır; var olan hesaba kendiliğinden bağlanmaz', async () => {
    const jwt = (iss: string, aud: string, claims: object) => new SignJWT({ email_verified: true, ...claims }).setProtectedHeader({ alg: 'RS256' }).setIssuer(iss).setAudience(aud).setIssuedAt().setExpirationTime('5m').sign(signKey);
    const google = (claims: object, aud = 'google-test') => jwt('https://accounts.google.com', aud, claims);
    const email = mailOf();
    const t = await google({ sub: email, email });
    const first = (await call('post', '/auth/google', undefined, { idToken: t }).expect(200)).body.data;
    const again = (await call('post', '/auth/google', undefined, { idToken: t }).expect(200)).body.data;
    const id = async (x: { accessToken: string }) => (await call('get', '/users/me', x.accessToken).expect(200)).body.data.id;
    expect(await id(again)).toBe(await id(first));
    await call('post', '/auth/google', undefined, { idToken: await google({ sub: 'x', email }, 'baska-uygulama') }).expect(401);
    await call('post', '/auth/google', undefined, { idToken: await google({ sub: 'x', email: mailOf(), email_verified: false }) }).expect(401);
    await call('post', '/auth/google', undefined, { idToken: 'sahte' }).expect(401);
    const { email: taken } = await signUp();
    await call('post', '/auth/google', undefined, { idToken: await google({ sub: 'y', email: taken }) }).expect(409).expect(code('ACCOUNT_EXISTS'));

    const nonce = randomUUID();
    const apple = await jwt('https://appleid.apple.com', 'apple-test', { sub: 'a1', email: mailOf(), nonce: createHash('sha256').update(nonce).digest('hex') });
    await call('post', '/auth/apple', undefined, { idToken: apple, nonce }).expect(200);
    await call('post', '/auth/apple', undefined, { idToken: apple, nonce: randomUUID() }).expect(401);
  });

  test('istek sınırı', async () => {
    const email = mailOf();
    for (let i = 0; i < 3; i++) await call('post', '/auth/forgot-password', undefined, { email }).expect(202);
    const r = await call('post', '/auth/forgot-password', undefined, { email }).expect(429).expect(code('RATE_LIMITED'));
    expect(Number(r.headers['retry-after'])).toBeGreaterThan(0);
  });
});

describe('profiller', () => {
  test('çocuk profili onay ister; yaş ve tür uyuşmalıdır; yeniden deneme çift profil açmaz', async () => {
    const { accessToken: t } = await signUp();
    const body = { id: randomUUID(), profileType: 'CHILD', nickname: 'Tilki', ageBand: 'AGE_6_8' };
    await call('post', '/learners', t, body).expect(403).expect(code('CONSENT_REQUIRED'));
    await call('post', '/learners', t, { ...body, consentVersion: 'eski' }).expect(409).expect(code('CONSENT_VERSION_OUTDATED'));
    await call('post', '/learners', t, { ...body, ageBand: 'AGE_18_PLUS', consentVersion: CONSENT_VERSION }).expect(400);
    for (let i = 0; i < 2; i++) await call('post', '/learners', t, { ...body, consentVersion: CONSENT_VERSION }).expect(201);
    const self = { profileType: 'SELF', nickname: 'Ben', ageBand: 'AGE_18_PLUS' };
    await call('post', '/learners', t, { id: randomUUID(), ...self }).expect(201);
    await call('post', '/learners', t, { id: randomUUID(), ...self }).expect(409).expect(code('SELF_PROFILE_EXISTS'));
    const list = (await call('get', '/learners', t).expect(200)).body.data;
    expect(list.map((l: { readingLevel: number }) => l.readingLevel)).toEqual([1, 3]);
    await call('patch', `/learners/${body.id}`, t, { nickname: null }).expect(400);
    await call('patch', `/learners/${body.id}`, t, { ageBand: 'AGE_9_12' }).expect(200);
  });

  test('başka hesabın profiline hiçbir uçtan erişilemez', async () => {
    const [a, b] = [await signUp(), await signUp()];
    const id = await child(a.accessToken);
    const t = b.accessToken;
    const c = await text(t);
    const session = await call('post', '/reading/sessions', a.accessToken, { learnerId: id, contentId: c.id, contentVersion: 1, answers: await rightAnswers(c.id), ...at(1) }, key()).expect(201);
    const tries: [Method, string, object?][] = [
      ['get', `/learners/${id}`], ['patch', `/learners/${id}`, { nickname: 'X' }], ['delete', `/learners/${id}`],
      ['post', `/learners/${id}/consents`, { action: 'WITHDRAWN', textVersion: CONSENT_VERSION }],
      ['post', '/learners', { id, profileType: 'CHILD', nickname: 'X', ageBand: 'AGE_9_12', consentVersion: CONSENT_VERSION }],
      ['get', `/reading/sessions/${session.body.data.id}`],
      ['post', '/reading/sessions', { learnerId: id, contentId: c.id, contentVersion: 1, answers: [0, 0, 0, 0], ...at(1) }],
      ['post', '/exercises/sessions', { learnerId: id, ...(await exercise(t, 'COLOR_TRAP')), stage: 1, errors: 0, ...at(1) }],
      ['post', `/learners/${id}/learning-plan/generate`], ['post', `/learners/${id}/learning-engine/evaluate`],
      ...['learning-profile', 'learning-plan', 'learning-plan/weekly', 'learning-engine/decisions', 'learning-engine/recommendations'].map((p): [Method, string] => ['get', `/learners/${id}/${p}`]),
      ...['/reading/sessions', '/exercises/sessions', '/progress/overview', '/progress/daily', '/progress/weekly', '/progress/reading', '/gamification/summary', '/gamification/badges', '/learning-plans/today', '/learning-plans/weekly'].map(
        (p): [Method, string] => ['get', `${p}?learnerId=${id}`],
      ),
    ];
    for (const [m, p, body] of tries) {
      const r = await call(m, p, t, body, key());
      expect([m, p, r.status, r.body.error?.code]).toEqual([m, p, 403, 'FORBIDDEN']);
    }
    await call('get', `/learners/${id}`, a.accessToken).expect(200);
  });

  test('onay geri çekilince kayıtlar silinir ve yenisi alınmaz', async () => {
    const { accessToken: t } = await signUp();
    const learnerId = await child(t);
    const c = await text(t);
    const body = { learnerId, contentId: c.id, contentVersion: 1, answers: await rightAnswers(c.id), ...at(1) };
    const k = key();
    await call('post', '/reading/sessions', t, body, k).expect(201);
    const consent = (action: string) => call('post', `/learners/${learnerId}/consents`, t, { action, textVersion: CONSENT_VERSION }).expect(200);
    expect((await consent('WITHDRAWN')).body.data.consentActive).toBe(false);
    expect(await db.readingSession.count({ where: { learnerId } })).toBe(0);
    await call('post', '/reading/sessions', t, body, k).expect(403).expect(code('CONSENT_REQUIRED'));
    await consent('GRANTED');
    await call('post', '/reading/sessions', t, body, k).expect(201);
    expect((await db.consent.findMany({ where: { learnerId }, orderBy: { at: 'asc' } })).map((x) => x.action)).toEqual(['GRANTED', 'WITHDRAWN', 'GRANTED']);
  });
});

describe('içerik', () => {
  test('süzme, sayfalama ve doğru şıkkın gizlenmesi', async () => {
    const { accessToken: t } = await signUp();
    const r = (await call('get', '/content?level=1&type=READING&page=2&limit=10', t).expect(200)).body;
    expect(r.meta).toEqual({ page: 2, limit: 10, total: 14 });
    expect(r.data).toHaveLength(4);
    expect(r.data.every((c: { level: number }) => c.level === 1)).toBe(true);
    await call('get', '/content?limit=1000', t).expect(400);
    await call('get', '/content?bilinmeyen=1', t).expect(400);
    const c = await text(t, 1);
    const q = (await call('get', `/content/${c.id}/questions`, t).expect(200)).body.data;
    expect(Object.keys(q[0]).sort()).toEqual(['options', 'position', 'prompt']);
    expect((await call('get', `/content/${c.id}`, t).expect(200)).body.data.text.length).toBeGreaterThan(50);
    await call('get', `/content/${c.id}?version=99`, t).expect(404);
    expect((await call('get', '/content/levels', t).expect(200)).body.data).toHaveLength(3);
  });

  test('yayımlanan sürüm değiştirilemez', async () => {
    const v = await db.contentVersion.findFirstOrThrow({ include: { questions: true } });
    await expect(db.contentVersion.update({ where: { id: v.id }, data: { title: 'x' } })).rejects.toThrow('immutable');
    await expect(db.contentQuestion.update({ where: { id: v.questions[0].id }, data: { answer: 0 } })).rejects.toThrow('immutable');
  });
});

describe('oturumlar', () => {
  test('okumayı sunucu puanlar; aynı anahtar çift kayıt oluşturmaz', async () => {
    const { accessToken: t } = await signUp();
    const learnerId = await child(t);
    const c = await text(t);
    const body = { learnerId, contentId: c.id, contentVersion: 1, answers: await rightAnswers(c.id), ...at(5) };
    const k = key();
    const all = await Promise.all(Array.from({ length: 5 }, () => call('post', '/reading/sessions', t, body, k).expect(201)));
    expect(new Set(all.map((r) => r.body.data.id)).size).toBe(1);
    expect(all[0].body.data).toMatchObject({ wpm: Math.round(c.wordCount / 2), comprehension: 100, stars: 3, repeat: false });
    await call('post', '/reading/sessions', t, { ...body, ...at(9) }, k).expect(409).expect(code('IDEMPOTENCY_CONFLICT'));
    // Daha eski bir okuma geç gelirse ilk okuma odur.
    const late = await call('post', '/reading/sessions', t, { ...body, ...at(60) }, key()).expect(201);
    expect(late.body.data.repeat).toBe(false);
    const list = (await call('get', `/reading/sessions?learnerId=${learnerId}`, t).expect(200)).body;
    expect(list.data.map((s: { repeat: boolean }) => s.repeat)).toEqual([true, false]);
    expect(list.meta.total).toBe(2);
  });

  test('geçersiz okuma reddedilir; 6–8 yaşta hız verilmez', async () => {
    const { accessToken: t } = await signUp();
    const learnerId = await child(t, { ageBand: 'AGE_6_8' });
    const c = await text(t, 1);
    const ok = { learnerId, contentId: c.id, contentVersion: 1, answers: await rightAnswers(c.id), ...at(1) };
    const bad = [{ ...ok, activeMs: 10 * 60_000 }, { ...ok, answers: [0] }, { ...ok, answers: ok.answers.map(() => 9) }, { ...ok, wpm: 900 }, { ...ok, learnerId: 'x' }, { ...ok, ...at(-3 * 24 * 60) }, { ...ok, completedAt: ok.startedAt, startedAt: ok.completedAt }];
    for (const b of bad) await call('post', '/reading/sessions', t, b, key()).expect(400).expect(code('INVALID_REQUEST'));
    await call('post', '/reading/sessions', t, ok).expect(400);
    await call('post', '/reading/sessions', t, { ...ok, contentId: randomUUID() }, key()).expect(404);
    expect((await call('post', '/reading/sessions', t, ok, key()).expect(201)).body.data.wpm).toBeNull();
    expect((await call('get', `/progress/overview?learnerId=${learnerId}`, t).expect(200)).body.data.lastReading.wpm).toBeNull();
  });

  test('egzersiz kuralları, bölge ilerlemesi, program ve gelişim', async () => {
    const { accessToken: t } = await signUp();
    const learnerId = await child(t);
    const [c, second] = [await text(t), await text(t, 2, 1)];
    const q = `?learnerId=${learnerId}`;
    const play = async (code: string, over: object) => call('post', '/exercises/sessions', t, { learnerId, ...(await exercise(t, code)), errors: 0, ...at(0.01, 1), ...over }, key());
    const plan = async () => (await call('get', `/learning-plans/today${q}`, t).expect(200)).body.data.tasks as { type: string; done: boolean; contentId: string }[];
    const on = { contentId: c.id, contentVersion: 1 };

    expect((await plan()).map((x) => [x.type, x.done])).toEqual([['WARMUP', false], ['READING', false], ['SPEED_DRILL', false]]);
    expect((await play('COLOR_TRAP', {})).status).toBe(400);
    expect((await play('COLOR_TRAP', { stage: 6 })).status).toBe(400);
    expect((await play('COLOR_TRAP', { stage: 1, ...on })).status).toBe(400);
    expect((await play('WORD_HUNT', {})).status).toBe(400);
    expect((await play('COLOR_TRAP', { stage: 1, errors: 2 })).body.data.stars).toBe(2);
    expect((await play('PACED_READING', on)).body.data.stars).toBeNull();

    await call('post', '/reading/sessions', t, { learnerId, ...on, answers: await rightAnswers(c.id), ...at(0.01) }, key()).expect(201);
    const summary = async () => (await call('get', `/gamification/summary${q}`, t).expect(200)).body.data;
    expect((await summary()).regions.map((r: { unlocked: boolean }) => r.unlocked)).toEqual([true, false, false, false, false, false]);
    for (const code of ['WORD_HUNT', 'ORDERING', 'LETTER_FIND']) expect((await play(code, on)).status).toBe(201);
    const s = await summary();
    expect(s).toMatchObject({ stars: 12, maxStars: 72 });
    expect(s.regions[0]).toMatchObject({ contentId: c.id, completed: true });
    expect(s.regions[1]).toMatchObject({ contentId: second.id, unlocked: true, completed: false });
    expect(s.stages).toContainEqual({ code: 'COLOR_TRAP', stage: 2, maxStage: 5 });
    expect(s.stages).toContainEqual({ code: 'LETTER_FIND', stage: 1, maxStage: 5 });
    const badges = (await call('get', `/gamification/badges${q}`, t).expect(200)).body.data as { code: string; earned: boolean }[];
    expect(badges.filter((b) => b.earned).map((b) => b.code)).toEqual(['FIRST_READING', 'FIRST_REGION']);

    const p = await plan();
    expect(p.every((x) => x.done)).toBe(true);
    expect(p.find((x) => x.type === 'READING')!.contentId).toBe(second.id);
    const o = (await call('get', `/progress/overview${q}`, t).expect(200)).body.data;
    expect(o).toMatchObject({ todayMs: 7 * 60_000, totalMs: 7 * 60_000, readings: 1, exercises: 5, streakDays: 1 });
    expect((await call('get', `/progress/daily${q}`, t).expect(200)).body.data).toHaveLength(30);
    expect((await call('get', `/progress/weekly${q}`, t).expect(200)).body.data.at(-1)).toMatchObject({ activeDays: 1, readings: 1 });
    expect((await call('get', `/progress/reading${q}`, t).expect(200)).body.data).toHaveLength(1);
  });
});

describe('öğrenme motoru', () => {
  const engine = (t: string, id: string) => ({
    get: async (p: string) => (await call('get', `/learners/${id}/${p}`, t).expect(200)).body,
    post: async (p: string) => (await call('post', `/learners/${id}/${p}`, t).expect(200)).body,
  });

  test('plan bir kez oluşur, kararlar kaydedilir, senkronla tamamlanır', async () => {
    const { accessToken: t } = await signUp();
    const id = await child(t);
    const e = engine(t, id);
    for (const p of ['learning-profile', 'learning-plan', 'learning-engine/recommendations']) expect((await e.get(p)).data).toBeNull();
    const plans = await Promise.all(Array.from({ length: 4 }, () => e.post('learning-plan/generate')));
    expect(new Set(plans.map((p) => p.data.id)).size).toBe(1);
    expect(await db.learningPlan.count({ where: { learnerId: id } })).toBe(1);
    const decisions = await e.get('learning-engine/decisions?limit=100');
    const selections = decisions.data.filter((d: { type: string; ruleCode: string }) => d.type === 'EXERCISE_SELECTION' && !d.ruleCode.startsWith('STAGE'));
    expect(selections).toHaveLength(plans[0].data.tasks.length);
    expect(decisions.data.find((d: { type: string; ruleCode: string }) => d.type === 'RULE' && d.ruleCode === 'DATA_001')).toMatchObject({ type: 'RULE', ruleVersion: '1.0.0', reason: 'INSUFFICIENT_READING_DATA' });

    const task = plans[0].data.tasks.find((x: { area: string }) => x.area === 'READING');
    await call('post', '/reading/sessions', t, { learnerId: id, contentId: task.contentId, contentVersion: 1, answers: await rightAnswers(task.contentId), ...at(0.01) }, key()).expect(201);
    const after = (await e.get('learning-plan')).data;
    expect(after.tasks.filter((x: { done: boolean }) => x.done).map((x: { area: string }) => x.area)).toEqual(['READING']);
    expect((await e.get('learning-engine/recommendations')).data.next.done).toBe(false);
    const week = (await e.get('learning-plan/weekly')).data;
    expect(week).toHaveLength(7);
    expect(week[0].tasks).toEqual(plans[0].data.tasks.map(({ done: _, ...x }: { done: boolean }) => x));
    const total = decisions.meta.total;
    await e.post('learning-engine/evaluate');
    await e.post('learning-engine/evaluate');
    expect((await e.get('learning-engine/decisions')).meta.total).toBe(total);
  });

  test('düşük anlama metin düzeyini gerekçesiyle indirir; eski sürüm kararları durur; onay kalkınca hepsi silinir', async () => {
    const { accessToken: t } = await signUp();
    const id = await child(t);
    const e = engine(t, id);
    await db.learningDecision.create({ data: { learnerId: id, type: 'RULE', reason: 'ESKI', ruleCode: 'COMP_001', ruleVersion: '0.9.0', input: {} } });
    for (let n = 0; n < 3; n++) {
      const c = await text(t, 2, n);
      const wrong = (await rightAnswers(c.id)).map((a) => (a + 1) % 3);
      await call('post', '/reading/sessions', t, { learnerId: id, contentId: c.id, contentVersion: 1, answers: wrong, ...at(10 - n) }, key()).expect(201);
    }
    const p = (await e.post('learning-engine/evaluate')).data;
    expect(p).toMatchObject({ level: 1, comprehension: { samples: 0, average: null, status: 'INSUFFICIENT_DATA' }, rulesetVersion: '1.0.0' });
    expect(p.messages[0]).toBe('Bir süre daha kolay metinlerle çalışacağız.');
    const list = (await e.get('learning-engine/decisions')).data as { type: string; ruleVersion: string; input: object }[];
    expect(list.find((d) => d.type === 'LEVEL_CHANGE')).toMatchObject({ selected: 'LEVEL_1', ruleCode: 'LEVEL_001', input: { from: 2 } });
    expect(list.map((d) => d.ruleVersion)).toContain('0.9.0');
    const reading = (await e.post('learning-plan/generate')).data.tasks.find((x: { area: string }) => x.area === 'READING');
    expect((await call('get', `/content/${reading.contentId}`, t).expect(200)).body.data.level).toBe(1);

    expect(JSON.stringify((await call('get', '/users/me/export', t).expect(200)).body)).toContain('LEVEL_001');
    await call('post', `/learners/${id}/consents`, t, { action: 'WITHDRAWN', textVersion: CONSENT_VERSION }).expect(200);
    expect(await db.learningDecision.count({ where: { learnerId: id } })).toBe(0);
    expect((await e.get('learning-profile')).data).toBeNull();
    await call('post', `/learners/${id}/learning-plan/generate`, t).expect(403).expect(code('CONSENT_REQUIRED'));
  });
});

describe('hesap ve ortak kurallar', () => {
  test('silme ve indirme yeni giriş ister; silinen hesaptan iz kalmaz', async () => {
    const u = await signUp();
    const learnerId = await child(u.accessToken);
    const session = { id: u.refreshToken.split('.')[0] };
    await db.authSession.update({ where: session, data: { authenticatedAt: new Date(Date.now() - 11 * 60_000) } });
    const fresh = (await call('post', '/auth/refresh', undefined, { refreshToken: u.refreshToken }).expect(200)).body.data;
    for (const [m, p] of [['delete', '/users/me'], ['get', '/users/me/export'], ['delete', `/learners/${learnerId}`]] as [Method, string][]) {
      await call(m, p, fresh.accessToken).expect(403).expect(code('REAUTH_REQUIRED'));
    }
    const { accessToken } = (await call('post', '/auth/login', undefined, { email: u.email, password: PASSWORD }).expect(200)).body.data;
    const dump = JSON.stringify((await call('get', '/users/me/export', accessToken).expect(200)).body);
    expect(dump).toContain(u.email);
    expect(dump).not.toMatch(/passwordHash|refreshHash|codeHash/);
    await call('delete', '/users/me', accessToken).expect(204);
    await call('get', '/users/me', accessToken).expect(401);
    expect(await db.learner.count({ where: { id: learnerId } })).toBe(0);
    expect(await db.consent.count({ where: { learnerId } })).toBe(0);
    expect(JSON.stringify(await db.auditLog.findMany())).not.toContain(u.email);
  });

  test('açık uçlar dışında her uç giriş ister', async () => {
    const server = app.getHttpAdapter().getInstance() as { router: { stack: { route?: { path: string; methods: Record<string, boolean> } }[] } };
    const routes = server.router.stack.flatMap((l) => (l.route && !l.route.path.includes('*') ? Object.keys(l.route.methods).filter((m) => ['get', 'post', 'patch', 'delete'].includes(m)).map((m) => [m, l.route!.path] as const) : []));
    const open: string[] = [];
    for (const [m, p] of routes) {
      const r = await request(app.getHttpServer())[m as Method](p.replace(/:\w+/, randomUUID()));
      if (r.status !== 401) open.push(p.replace('/api/v1', '').replace(/\/$/, ''));
    }
    expect(routes.length).toBeGreaterThan(40);
    expect([...new Set(open)].sort()).toEqual(
      ['/health', ...['register', 'resend-verification', 'verify-email', 'login', 'google', 'apple', 'refresh', 'forgot-password', 'reset-password'].map((p) => `/auth/${p}`)].sort(),
    );
  });

  test('bozuk JSON, bilinmeyen yol ve sağlık', async () => {
    await request(app.getHttpServer()).post('/api/v1/auth/login').set('Content-Type', 'application/json').send('{bozuk').expect(400).expect(code('INVALID_REQUEST'));
    await request(app.getHttpServer()).get('/api/v1/yok').expect(404).expect(code('NOT_FOUND'));
    const r = await request(app.getHttpServer()).get('/health').expect(200);
    expect(r.body).toEqual({ success: true, data: { status: 'ok' }, meta: null });
    expect(r.headers['x-request-id']).toBeTruthy();
  });
});
