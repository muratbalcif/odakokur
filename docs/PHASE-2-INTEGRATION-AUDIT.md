# Faz 2 entegrasyon denetimi

Tarih: 2026-12-15. Bu turda yalnızca inceleme yapıldı; Flutter ve backend kodu değiştirilmedi.

Kaynak sırası: çalışan Nest controller’ları, Prisma şeması ve Flutter `app/lib`. `docs/faz-0/` tasarım notudur. Faz 0’daki uç listesi ile çalışan API aynı değildir. Mobil entegrasyon çalışan koda uyar. Backend, mobil kolaylığı için yeniden şekillendirilmez.

Üretim adresi repoda yok. `API_BASE_URL` ortam değişkeni olarak verilecek. Yerel geliştirme öneki `http://127.0.0.1:3000/api/v1` (`PORT` varsayılanı 3000, global prefix `api/v1`). `GET /health` bu önekin dışındadır.

## 1. Flutter’ın bugünkü hali

Uygulama `app/` altında, paket adı `odakokur`. Giriş `app/lib/main.dart`: `Store.load()` ardından `OdakOkurApp`. Yaş bandı yoksa `OnboardingScreen`, varsa `HomeShell`.

Klasör yapısı düz. Özellik klasörü, repository, HTTP istemcisi veya ortam dosyası yok.

| Dosya | Sorumluluk |
|---|---|
| `main.dart` | Giriş, tema, onboarding kapısı |
| `store.dart` | Tek durum nesnesi ve kalıcılık |
| `home.dart` | Sekmeler: Dünyam, Oyunlar, Oku, Gelişim; ayarlar |
| `world.dart`, `scenes.dart`, `friends.dart` | Altı bölge, karakterler, duraklar |
| `reading.dart` | Okuma, anlama soruları, sonuç |
| `texts.dart`, `more_texts.dart` | Derlenmiş metin kütüphanesi |
| `game.dart`, `focus_games.dart`, `games_tab.dart` | Kelime avı, sıraya koy, harf, sayı, renk, fark, hafıza |
| `training.dart` | Tempolu okuma ve kelime grupları |
| `progress.dart` | Gelişim grafikleri |
| `activity.dart`, `active_timer.dart`, `motion.dart`, `sounds.dart`, `palette.dart`, `onboarding.dart` | Oyun kabuğu, süre, animasyon, ses, renk, ilk kurulum |

State management: tek global `ChangeNotifier` (`late Store store`) ve `ListenableBuilder`. Provider, Riverpod veya Bloc yok. Bu yapı korunur.

Yerel saklama: `shared_preferences`, tek anahtar `state-v1`, bütün durum tek JSON. Alanlar: `ageBand`, `goalMinutes`, `fontSize`, `themeMode`, `sound`, `attempts`, `games`. Secure storage, SQLite ve kuyruk yok. Token yok; SharedPreferences’a token yazılmayacak.

Hesap yok. Uygulama açılışında yaş bandı varsa doğrudan ana kabuğa girer. Çıkış, `Store.clear()`.

### Öğrenme Dünyası

Altı bölge `world.dart` içinde sabittir: Merak Ormanı (Tilki Fındık), Keşif Körfezi (Yunus Dalga), Yıldız Tepesi (Baykuş Bilge), Rüzgâr Vadisi (Kartal Poyraz), Buz Ülkesi (Penguen Pıtır), Zaman Şehri (Kaplumbağa Tosbi). Görseller kodla çizilir; ağ görseli yok.

Bölge metinleri, seçili düzeyin ilk altı `ReadingText` kaydıdır (`Store.worldTexts`). Duraklar: `oku`, `kelime`, `sira`, `harf`. Yıldızlar hızdan değil anlamadan ve hata sayısından gelir. Bölge, önceki bölge bitince veya metin antrenmanda okununca açılır. Karakterin ayrı bir ilerleme kaydı yoktur; bölge sırasına bağlıdır.

### Okuma ve egzersiz kaydı

Okuma `ActiveTimer` ile yalnızca etkin süreyi (`activeMs`) tutar. `startedAt` yoktur. Bitişte `Attempt` yazılır: `textId` (ör. `tohum-v1`), düzey, kelime, süre, doğru/yanlış sayısı, `repeat`, `at`. Şık dizisi saklanmaz. Tekrar, aynı `textId` daha önce okunduysa istemcide işaretlenir.

Egzersiz `GameResult`: isteğe bağlı `stop` (`metinId/kelime` gibi), aşama, hata sayısı, `activeMs`, `at`. Ayrı skor alanı yok. Yıldız: 0 hata 3, en çok 2 hata 2, aksi 1. Hız çalışmalarında yıldız gösterilmez (`isDrill`).

Kayıt önce listeye eklenir, sonra `save()` çağrılır. Yazma başarısız olursa öğe listeden çıkar. Ağ yok; çevrimdışı zaten varsayılan çalışma biçimidir.

### İçerik

42 metin `texts.dart` ve `more_texts.dart` içinde derlenmiştir. Kimlik `slug-vN` biçimindedir (`tohum-v1`). Sürüm yeni kimlikle gelir; gövde yerinde değiştirilmez. Soru doğru şıkları istemci kaynağındadır. `app/tool/export_content.dart` bu metinleri `backend/prisma/content.json` dosyasına yazar; seed oradan yükler. Slug, sürümden önceki parçadır; harita bölgesi her düzeyde ilk altı metindir. Aktarılmamış ikinci bir içerik deposu yok.

### Gelişim

`ProgressView` aynı düzeydeki ilk okumaların anlama yüzdesini ve (6–8 hariç) WPM çubuklarını çizer. Boş düzeyde “Bu seviyede henüz sonuç yok…” metni vardır. Dikkat oyunlarının aşama ve hata özeti kart olarak gelir. Günlük süre `Store.todayMs` ile hesaplanır; haftalık özet ekranı yoktur. Hesaplar tamamen yerel listedendir.

Test: `app/test/app_test.dart` mevcut oyun, okuma ve mağaza davranışını kapsar. Ağ testi yok.

## 2. Backend’in çalışan sözleşmesi

Modüller `backend/src/modules` altındadır. Swagger üretimde kapalıdır; geliştirmede `GET /docs`. Şema `setup.ts` içindeki `openapi()` ile controller’lardan üretilir.

Başarılı gövde her zaman:

```json
{ "success": true, "data": {}, "meta": null }
```

Sayfalı listede `data` dizi, `meta` ise `{ "page", "limit", "total" }` olur. Sayfalama sorgusu `page` (1–10000, varsayılan 1) ve `limit` (1–100, varsayılan 20).

Hata:

```json
{ "success": false, "error": { "code": "INVALID_REQUEST", "message": "İstek geçersiz.", "requestId": "…", "details": ["…"] } }
```

`details` yalnızca varsa gelir. `requestId` yanıt gövdesindedir; başarılı istekte `X-Request-Id` başlığı da yazılır.

Kimlik: `Authorization: Bearer <access>`. Access JWT HS256, `type: access`, `sub` kullanıcı, `sessionId` oturum. Süre 15 dakika. Oturum satırı silinmişse süre dolmadan da 401 döner. Refresh gövdede `{ "refreshToken" }` alır; biçim `sessionId.secret`. Süre 60 gün. Yenileme eski belirteci düşürür. Aynı belirtecin 30 saniyelik kısa penceresi vardır; daha eski yeniden kullanım oturumu kapatır (`user.refresh_reuse`). Aynı anda birden fazla yenileme istemcide tek uçuşa indirilmelidir.

Hassas işlemler (hesap silme, veri dışa aktarma, profil silme, onay geri çekme) son 10 dakikada parola veya sosyal giriş ister. Yalnızca refresh yetmez: `REAUTH_REQUIRED`.

### Uçlar

Hepsi ` /api/v1` altındadır. Yazılmayan gövde `data: null` dönebilir. 204 uçları boş başarı sayılmalıdır.

| Yöntem | Yol | Gövde / sorgu | Not |
|---|---|---|---|
| POST | `/auth/register` | `email`, `password` (10–128), isteğe bağlı `firstName`, `lastName` | Doğrulama kodu gönderir; oturum vermez |
| POST | `/auth/resend-verification` | `email` | 202; kayıtlı olup olmadığını söylemez |
| POST | `/auth/verify-email` | `email`, `code` (6 hane), isteğe bağlı `deviceName` | `TokensDto` |
| POST | `/auth/login` | `email`, `password`, isteğe bağlı `deviceName` | Doğrulanmamış hesap: `EMAIL_NOT_VERIFIED` |
| POST | `/auth/google` | `idToken`, isteğe bağlı `deviceName` | İstemci kimliği yoksa `PROVIDER_NOT_CONFIGURED` (503) |
| POST | `/auth/apple` | `idToken`, `nonce` (16–200), isteğe bağlı `deviceName` | Aynı 503 kuralı |
| POST | `/auth/refresh` | `refreshToken` | Yeni çift; eskisi düşer |
| POST | `/auth/forgot-password` | `email` | 202 |
| POST | `/auth/reset-password` | `email`, `code`, `newPassword` | 204; bütün oturumlar kapanır |
| POST | `/auth/change-password` | `currentPassword`, `newPassword` | 204; diğer oturumlar kapanır |
| POST | `/auth/logout` | — | 204; bu oturum |
| GET | `/auth/sessions` | — | `{ id, deviceName, lastUsedAt, current }[]` |
| DELETE | `/auth/sessions/:id` | — | 204 |
| GET | `/users/me` | — | `id`, `email`, `firstName`, `lastName`, `createdAt`, `currentConsentVersion` |
| PATCH | `/users/me` | `firstName`, `lastName` | İkisi de null olabilir |
| GET | `/users/me/export` | — | Yeniden giriş gerekir |
| DELETE | `/users/me` | — | 204; yeniden giriş gerekir |
| POST | `/learners` | `CreateLearnerDto` | 201. `id` istemcide üretilen UUID |
| GET | `/learners` | — | Sahibin profilleri, eskiye göre |
| GET | `/learners/:id` | — | Başkasına ait ve yok aynı: `FORBIDDEN` |
| PATCH | `/learners/:id` | `nickname`, `ageBand`, `goalMinutes` (5–60), `avatar` (`^[a-z0-9-]{1,30}$`) | |
| DELETE | `/learners/:id` | — | 204, kalıcı silme, yeniden giriş. Arşiv ucu yok |
| POST | `/learners/:id/consents` | `action` `GRANTED` \| `WITHDRAWN`, `textVersion` | Geri çekme okuma ve egzersiz kayıtlarını siler |
| GET | `/content` | `page`, `limit`, isteğe bağlı `level` 1–3, `type`, `sort` `level` \| `-level` | Sayfalı `ContentItemDto`. Gövde yok |
| GET | `/content/levels` | — | Düzey ve adet |
| GET | `/content/:id` | isteğe bağlı `version` | Metin, `words`, `ordering`. Yoksa en yeni yayımlanmış |
| GET | `/content/:id/questions` | isteğe bağlı `version` | `position`, `prompt`, `options`. Doğru şık yok |
| POST | `/reading/sessions` | `CreateReadingDto` + `Idempotency-Key` UUID | 201. Yıldız ve WPM sunucuda |
| GET | `/reading/sessions` | `learnerId`, `page`, `limit` | Yeniden eskiye |
| GET | `/reading/sessions/:id` | — | |
| GET | `/exercises` | — | Kod, kurallar, sürüm |
| GET | `/exercises/:id` | — | |
| POST | `/exercises/sessions` | `CreateExerciseSessionDto` + `Idempotency-Key` | 201 |
| GET | `/exercises/sessions` | `learnerId`, `page`, `limit` | |
| GET | `/progress/overview` | `learnerId` | Bugün, hafta, toplam, seri, son ilk okuma |
| GET | `/progress/daily` | `learnerId` | Son 30 gün, boş günler 0 |
| GET | `/progress/weekly` | `learnerId` | Son 12 hafta |
| GET | `/progress/reading` | `learnerId` | Her metnin ilk okunuşu: WPM ve anlama birlikte |
| GET | `/gamification/summary` | `learnerId` | Bölge, durak yıldızı, aşama. Yazma ucu yok |
| GET | `/gamification/badges` | `learnerId` | Dört rozet, kazanıldı bayrağı |
| GET | `/learning-plans/today` | `learnerId` | Isınma, okuma, hız adımları |
| GET | `/learning-plans/weekly` | `learnerId` | Son 7 günde hedef |

`TokensDto`: `accessToken`, `refreshToken`, `expiresInSec` (900).

`LearnerDto`: `id`, `profileType` (`SELF` \| `CHILD`), `nickname`, `ageBand` (`AGE_6_8`, `AGE_9_12`, `AGE_13_17`, `AGE_18_PLUS`), `avatar`, `goalMinutes`, `readingLevel` (1–3), `consentActive`. `SELF` yalnızca `AGE_18_PLUS`. `CHILD` oluştururken `consentVersion` zorunlu ve `users/me.currentConsentVersion` ile aynı olmalı (`CONSENT_VERSION`, şu an `2026-12-taslak`). Aynı istemci `id` ile yeniden deneme ikinci profil açmaz. İkinci `SELF` `SELF_PROFILE_EXISTS` döner.

`ContentItemDto`: `id` (UUID), `slug`, `type` (yalnızca `READING`), `level`, `ageMin`, `ageMax`, `region` (1–6 veya null), `version`, `title`, `wordCount`, `estimatedMinutes`.

Okuma oluşturma: `learnerId`, `contentId`, `contentVersion`, `answers` (şık indisleri, soru sırasıyla), `startedAt`, `completedAt`, `activeMs` (1 … 4 saat). `activeMs`, başlangıç-bitiş aralığına sığmalıdır. `completedAt` bir günden fazla gelecekte olamaz. Sunucu doğru sayısını hesaplar. Aynı anahtar ve aynı gövde ilk kaydı döner; farklı gövde `IDEMPOTENCY_CONFLICT`. Oturum kimliği sunucudadır; istemci kimliği `Idempotency-Key` başlığıdır. `repeat` sunucuda, tamamlanma zamanına göre hesaplanır. `AGE_6_8` ve 10–700 dışı WPM için `wpm` null. Yıldız: anlama 100 ise 3, 50 ve üstü 2, aksi 1.

Egzersiz oluşturma: `learnerId`, `exerciseId`, `exerciseVersion`, isteğe bağlı `stage`, isteğe bağlı `contentId` + `contentVersion`, `errors`, zaman alanları. Katalog kodları: `NUMBER_TABLE`, `LETTER_FIND` (içerik isteğe bağlı), `COLOR_TRAP`, `ODD_ONE_OUT`, `LIGHT_SEQUENCE`, `WORD_HUNT`, `ORDERING`, `PACED_READING`, `WORD_GROUPS`. Harita durakları `READING`, `WORD_HUNT`, `ORDERING`, `LETTER_FIND`. Hız çalışmalarında `starErrors` null olduğu için `stars` null. Şık şık cevap dizisi yoktur; yalnızca hata sayısı vardır.

Oyunlaştırma saklanan ödül tablosu değildir. Yıldız ve rozet kabul edilmiş oturumlardan hesaplanır. Ayrı “ödül al” ucu yoktur; çift ödül bu yüzden oluşmaz. Çevrimdışı yıldız, sunucu kabul edene kadar geçicidir.

İçerik ve egzersiz listeleri de bearer ister. Açık uçlar yalnızca auth kayıt/giriş/yenileme/sıfırlama ve `/health` uçlarıdır.

Google ve Apple doğrulama kodu vardır (`social.service.ts`). `GOOGLE_CLIENT_IDS` ve `APPLE_CLIENT_IDS` boşsa uç 503 döner. Bu ortamda mobil SDK bağlanmayacak; kimlikler tanımlanıp canlıda doğrulanınca ayrı dilim olur.

## 3. Faz 0 belgesi ile sapma

`docs/faz-0/6-ENTEGRASYON-SOZLESMESI.md` ve `openapi.yaml` çalışan API değildir. Kullanılmayacak örnekler:

- `POST /v1/auth/email/code` ve `GET /v1/me` yok. Karşılıkları `POST /api/v1/auth/register` ile `GET /api/v1/users/me`.
- `POST /v1/learners/{id}/sync` yok. Toplu imleçli senkron uç yoktur.
- Tema, ses ve yazı boyutu faz 0’da da yalnızca cihazda kalır. Bunu doğrulayan bir tercih ucu da yoktur.

Mobil kuyruk, kayıtları tek tek `POST /reading/sessions` ve `POST /exercises/sessions` ile, aynı `Idempotency-Key` ile gönderir. Dünya ilerlemesi için yazma kuyruğu gerekmez; `GET /gamification/summary` otoritedir.

## 4. Eşleme

| Flutter | Backend | Boşluk |
|---|---|---|
| `ageBand` 0–3 | `AGE_6_8` … `AGE_18_PLUS` | Onboarding hesap açmaz; hesap sonrası profil seçimi gerekir |
| `goalMinutes` | `Learner.goalMinutes` | Hesap tercihi değil, profil alanı |
| `fontSize`, `themeMode`, `sound` | Yok | Cihazda kalır. Uç uydurulmayacak |
| `ReadingText.id` `tohum-v1` | `slug` + `version` + içerik UUID | Oyunlar slug’a değil UUID’ye bağlanmalı; yerel eşleme tablosu şart |
| `Question.answer` | Sorularda yok | Çevrimdışı puan, paketlenmiş sürümün şık anahtarıyla geçici kalır; kesin yıldız sunucu yanıtıdır |
| `Attempt` | `CreateReadingDto` | `startedAt`, şık dizisi ve idempotency anahtarı bugün yazılmıyor |
| `Attempt.repeat` | Sunucunun `repeat` alanı | İstemci işareti gösterim için kalabilir; grafik sunucu bayrağını kullanır |
| `GameResult` | `CreateExerciseSessionDto` | Egzersiz UUID/sürüm, içerik UUID, `startedAt`, idempotency anahtarı yok |
| `StopKind` | `READING`, `WORD_HUNT`, `ORDERING`, `LETTER_FIND` | |
| `Drill.tempo` / `grup` | `PACED_READING` / `WORD_GROUPS` | |
| `AttentionGame` | `NUMBER_TABLE`, `LETTER_FIND`, `COLOR_TRAP`, `ODD_ONE_OUT`, `LIGHT_SEQUENCE` | |
| Dünya yıldızları | `gamification/summary` | Çevrimdışı geçici; kabul sonrası sunucu değeri gösterilir |
| Seçili profil | Yok | Yalnızca secure/yerel oturum durumunda, learnerId ile |

Mevcut yerel `attempts` ve `games`, hesap öncesi anonim kayıttır. Sunucuya kullanıcıya bağlamak için learner ve içerik UUID’si gerekir. Otomatik yükleme yapılmayacak. Strateji: ilk hesapta kullanıcıya “bu cihazdaki çalışmaları profiline aktar” sorusu; kabul ederse slug-sürüm eşlemesiyle okuma kayıtları, eşleşen egzersiz koduyla oyun kayıtları kuyruğa alınır. Eşleşmeyen kayıt cihazda kalır ve aktarılmaz. Reddedilirse anonim arşiv silinmez, yeni profil kayıtlarıyla karıştırılmaz.

## 5. Eksik uçlar

Çalışan API’de olmayan, bu fazda da backend’e eklenmeyecekler:

- Toplu senkron ve imleç (`/learners/:id/sync`).
- Profil arşivleme. Silme kalıcıdır ve yeniden giriş ister.
- Seçili profili sunucuda tutma.
- Tema, ses, yazı boyutu.
- Soru doğru şıkları.
- Egzersizin madde bazında doğru/yanlış listesi ve ayrı skor alanı. Kayıt `errors` + sunucu `stars`.
- Karakter varlığı. Karakterler bölge çizimidir.
- İçerik için `updatedSince` veya ETag. Sürüm numarası ve yerel cache yeter.
- PUT ile güncelleme. Güncellemeler PATCH.

Google ve Apple uçları kodda var, yapılandırma yok. Entegrasyon bu yüzden faz 2 kapsamı dışında bırakıldı.

## 6. Riskler

- Okuma ekranı `startedAt` tutmuyor. API bu alanı zorunlu tutuyor. Süre ölçer korunarak başlangıç zamanı eklenmeli; arayüz değişmemeli.
- Soru anahtarı API’de yok. Yeni, pakette olmayan metin çevrimdışıyken kesin yıldız gösteremez. Paketli 42 metin için geçici puan mevcut anahtarla sürer; sunucu yanıtı gelince o değer geçerli olur.
- `Idempotency-Key` kayıt kimliğidir. Aynı okumanın iki POST’u ancak aynı anahtar ve aynı gövdeyle güvenlidir. Anahtar yerel satırda, ilk yazmada üretilir.
- Profil değişince kuyruk, cache görünümü ve seçili `learnerId` karışmamalı. Kuyruk satırı learnerId taşır; gönderim seçili profilden değil satırın kendi kimliğinden yapılır.
- Çocuk profilinde onay yoksa yazma `CONSENT_REQUIRED`. Geri çekme sunucu kayıtlarını siler; cihazda o profile ait kuyruk ve önbellek de temizlenir.
- Access 15 dakikadır. Tek uçuşlu refresh şart. Başarısızlıkta secure storage ve oturum durumu temizlenir; öğrenme içerik cache’i hesapla birlikte silinir (çocuk verisi cihazda kalmasın). İlerleme kuyruğu gönderilemediyse çıkışta silinir; sunucuya hiç gitmemiş çocuk kaydı çıkıştan sonra tutulmaz.
- İçerik listesi sayfalıdır (en çok 100). 42 metin tek sayfaya sığar; istemci yine `meta.total` ile döngü kurar.
- Faz 0 sync belgesine göre yazılmış bir istemci çalışan API’ye uymaz.
- `backend/` ve `docs/` henüz git’te izlenmiyor. Mobil sözleşme bu dosyalardaki koda bağlı; commit ayrı karar.

## 7. Mimari karar

`app/lib` altındaki ekran dosyaları yerinde kalır. Önerilen `features/` ağacı zorunlu taşınma değildir. Yeni kod mevcut dosyaların yanına, şu sorumlulukla eklenir:

```text
app/lib/
  core/config/          ortam (API_BASE_URL)
  core/network/         istemci, istisna, tek uçuşlu refresh, bağlantı
  core/storage/         secure storage, yerel veritabanı, kuyruk tablosu
  core/sync/            kuyruk, yönetici, sınırlı yeniden deneme
  core/errors/          kullanıcıya gösterilecek hata
  data/                 API DTO ve repository
  main.dart, store.dart, world.dart, reading.dart, …   mevcut UI
```

Kurallar: widget HTTP ve veritabanı çağırmaz. `Store` öğrenme kurallarının yerel görünümü olarak kalır; ağ çağrısı repository’den gelir. API modelleri `Attempt` / `ReadingText` ile aynı sınıf olmaz. State management değiştirilmez.

Kuyruk durumları: `PENDING`, `SYNCING`, `SYNCED`, `FAILED`. Geçersiz gövde (400, 409) yeniden denenmez. Ağ, 429 ve 5xx sınırlı denenir (üst sınır, artan bekleme). Başarıda satır `SYNCED` olur. Uygulama açılışında `SYNCING` kalan satır `PENDING`’e döner.

Çevrimdışı sıra: önce yerel yaz, kuyruğa ekle, bağlantı varsa gönder. Okuma ve egzersiz ekranı ağ beklemeye alınmaz.

## 8. Dilimler

Her dilim bir öncekinin testiyle biter. UI ve oyun kuralları dilimler boyunca korunur.

1. Denetim (bu belge).
2. Ortam ve API istemcisi: GET/POST/PATCH/PUT/DELETE, zaman aşımı, JSON, `Authorization`, `X-Request-Id` okuma, hata kodu eşlemesi, bağlantı kontrolü. UI’ya bağlanmaz.
3. Secure storage ve auth: kayıt, doğrulama, giriş, refresh tek uçuş, açılışta oturum, çıkışta temizlik, şifre sıfırlama, `GET /users/me`. Google/Apple yok.
4. Learner repository: liste, oluşturma (istemci UUID), detay, güncelleme, silme, seçili profilin yerelde tutulması ve değişince izolasyon.
5. İçerik: sayfalı liste, ayrıntı, soru, sürüm cache. Paketli 42 metin çevrimdışı yedek olarak kalır.
6. Okuma: mevcut ekrana `startedAt`, şık dizisi ve idempotency anahtarı. Yerel yaz, kuyruk, `POST /reading/sessions`.
7. Egzersiz: beş etkinlik artı mevcut dikkat oyunları, katalog kodu ve sürümüyle aynı kuyruk.
8. Dünya ve gelişim: `gamification/summary` ve `progress/*` ile mevcut ekranları besle. Boş, yükleniyor, hata, çevrimdışı halleri. WPM anlama ile birlikte.
9. Testler: istemci, token, repository, kuyruk, profil izolasyonu, okuma ve egzersiz gönderimi. Android ve iOS derlemesi.

## 9. Faz 2 kapıları

Hepsi açık. Giriş, oturumun sürmesi, profil, içerik, çevrimdışı okuma, okuma ve egzersiz kaydı, dünya senkronu, gelişim, kuyruk, çift kayıt engeli, profil izolasyonu, iki platform derlemesi ve testler bu belgeden sonraki dilimlerde kapanır.
