# ODAKOKUR — DETAYLI GELİŞTİRME PROMPTLARI
Sürüm: 1.0 | 02.11.2026

## Kullanım
Promptları Cursor/Codex gibi kod ajanlarına sırayla verin. Her prompttan sonra diff, test sonuçları, migration ve kalan riskleri inceleyin. Bu belge mevcut GELISTIRME_PLANI.md ve TEKNIK_ANALIZ.md içindeki F0–F7, S1-01–08 ve kabul koşullarını genişletir. Marka adı geçicidir. Açık ürün kararları kesinleşmeden ödeme, sesli okuma ve çevrimdışı özellikleri üretime açmayın.

## Her promptun başına eklenecek ortak ajan talimatı
> Sen kıdemli full-stack yazılım mimarı ve uygulayıcısısın. Mevcut repoyu önce incele; çalışan kodu bozma, gereksiz yeniden yazım yapma. Next.js web, NestJS modüler monolit API, Prisma/PostgreSQL, Redis, Kotlin/Compose Android, SwiftUI iOS, OpenAPI sözleşmesi kullan. Clean Architecture sınırları, tenant izolasyonu, RBAC ve learner ownership uygula. Çocuk verilerinde minimizasyon ve audit gözet. Domain kurallarını sunucuda doğrula; istemci skoruna güvenme. Önce kısa uygulama planı ve etkilenen dosyaları bildir, ardından kodla. Her iş için unit/integration/E2E testleri, hata/empty/loading durumları ve erişilebilirlik kontrolleri ekle. Sonuçta değişen dosyaları, komutları, test çıktılarını, açık riskleri ve kabul kriteri durumunu raporla. Gerçekte çalıştırmadığın testi başarılı diye yazma.

## F0 — Ürün ve mimari doğrulama
### F0-01 — Karar kayıtları ve kapsam
**Prompt:** Repoda `docs/decisions/` altında ADR şablonu ve ilk ADR'leri oluştur. Yaş bantları (6–8, 9–12, 13–17, 18–25, 26+), pilot 9–12, 6–8 için hız yarışması yok, klinik iddia yok, üç platform, backend modüler monolit kararlarını belgele. Marka, sesli okuma, offline, ödeme, yaş doğrulama, içerik lisansı, retention ve pilot örneklem büyüklüğünü `OPEN_DECISIONS.md` içine sahip/son tarih/etki ile yaz. Açık kararlara varsayılan gerçek ürün kararı uydurma. **Kabul:** ADR'ler birbirini çelişkisiz referanslıyor; MVP ve sonraki faz kapsamı ayrılmış.

### F0-02 — PRD, kullanıcı akışları ve içerik kuralları
**Prompt:** `docs/product/PRD.md`, persona ve rol matrisi hazırla: PLATFORM_ADMIN, ORG_OWNER, TEACHER, GUARDIAN, LEARNER, ADULT_LEARNER. Kayıt→onay→profil→başlangıç testi→günlük plan→egzersiz→rapor akışını happy/edge/error durumlarıyla tanımla. FR-01–FR-13 için acceptance test senaryoları oluştur. İçerik için yaş, zorluk, dil, telif/lisans, uzman inceleme ve immutable version alanlarını belirt. **Kabul:** Her FR en az bir senaryoya izlenebilir.

### F0-03 — Tehdit modeli ve tasarım sistemi
**Prompt:** STRIDE odaklı tehdit modeli, veri akışları, çocuk verisi, IDOR, token çalınması, webhook replay, event sahteciliği ve içerik manipülasyonu risklerini `docs/security/` altında belgele. Web/mobil ortak design token dosyası tanımla: renk, tipografi, spacing, radius, focus, error, dark mode, reduced motion, 44px dokunma alanı; WCAG 2.2 AA hedefini test maddelerine dönüştür. **Kabul:** Her kritik risk için kontrol ve doğrulama testi var.

## F1 — Temel platform (S1-01–S1-08)
### F1-01 / S1-01 — Monorepo ve geliştirme ortamı
**Prompt:** Mevcut repo yapısını analiz et. Yoksa `apps/web`, `apps/api`, `apps/android`, `apps/ios`, `packages/contracts`, `packages/design-tokens`, `infra/` yapısını kur. Node paket yönetimi, lint/format, strict TS, environment example, Docker Compose ile Postgres/Redis, healthcheck ve tek komutla local start sağla. Secrets commit etme. Android/iOS iskeletleri için build yönergelerini yaz. **Kabul:** API health, web build, db migration ve lint komutları doğrulanabilir.

### F1-02 / S1-02 — OpenAPI-first sözleşme
**Prompt:** `/v1` REST API için OpenAPI 3.1 dosyası oluştur. Auth, learners, consent, contents, assessments, reading attempts, exercise sessions, plans, metrics, organizations, billing endpointlerini tanımla. Standart hata `{code,message,requestId,details?}`, pagination, idempotency header, 401/403/404/409/422/429 ve örnek DTO'lar ekle. TypeScript/Kotlin/Swift istemci üretimini CI'da drift kontrolüne bağla. **Kabul:** Sözleşme lint geçer; sunucu/istemci tipleri eşleşir.

### F1-03 / S1-03 — Auth ve RBAC
**Prompt:** NestJS Identity modülünü application/domain/infrastructure katmanlarıyla kur. Güvenli parola hash, e-posta doğrulama (provider adapter), kısa access token, refresh rotation, logout/revoke, brute force limit ve audit ekle. Kullanıcı çoklu role sahip olabilir; org rolü global rolden ayrıdır. `GET /v1/me` ve auth endpointlerini uygula. **Kabul:** Yetkisiz 401; role dışı 403; eski refresh token tekrar kullanımı engellenir; integration test var.

### F1-04 / S1-04 — Learner profili
**Prompt:** LearnerProfile için yaş bandı, locale, hedef, erişilebilirlik ayarları, nullable user bağlantısı ve durum alanlarını Prisma migration ile oluştur. `POST /v1/learners`, `GET /v1/learners/:id` ekle. Adult learner kendi profilini; guardian sadece bağlı çocuğu görebilsin. Başka kullanıcı ID'siyle sorguyu test et. **Kabul:** Ownership zorunlu; yaş bandı değişimi auditli.

### F1-05 / S1-05 — Consent state machine
**Prompt:** Consent ve GuardianLink domain state machine kur: pending, granted, revoked, expired; amaç/sürüm/tarih/actor kaydı tut. Çocuk profilinde gerekli izin olmadan veri işleme ve egzersiz başlatma engellensin. Onay geri alındığında aktif erişim anında kesilsin; veri silme/retention süreci ayrı işlesin. **Kabul:** Çifte onay idempotent; revoked durumda erişim yok; audit mevcut.

### F1-06 / S1-06 — UI bileşen kütüphanesi
**Prompt:** Web için token temelli Button, Input, Card, Progress, Dialog, Toast, EmptyState, LoadingState, ErrorState, Navigation, ExerciseShell oluştur. Compose ve SwiftUI karşılıklarını tasarım tokenlarına uygun oluştur. Dinamik font, screen reader, focus ve reduced motion destekle. **Kabul:** Bileşen örnek sayfası ve erişilebilirlik smoke testleri var.

### F1-07 / S1-07 — Onboarding ekranları
**Prompt:** Web/Android/iOS için karşılama, giriş, kayıt, yaş bandı, hedef, veli onayı, erişilebilirlik, başlangıç testi yönlendirme ekranlarını tasarla ve gerçek API durumlarına bağla. Her ekranda loading/empty/error/retry; navigasyon geri davranışı; form validation ve Türkçe metinler ekle. **Kabul:** 3 platformda kritik onboarding yolu çalışır; çocuk izinsiz devam edemez.

### F1-08 / S1-08 — CI ve smoke
**Prompt:** GitHub Actions pipeline: lint, typecheck, unit, integration (Postgres), OpenAPI drift, web build, Android build, iOS build için uygun macOS runner koşulu, dependency audit. PR koruma kuralları ve `docs/DEVELOPMENT.md` ekle. **Kabul:** Hatalı test PR'ı bloklar; secrets loglanmaz.

## F2 — Okuma ve değerlendirme
### F2-01 — İçerik editörlüğü ve sürümleme
**Prompt:** Content, ContentVersion, Question modellerini oluştur. Taslak→inceleme→onay→yayın workflow; yayınlanan version immutable; revizyon yeni version oluşturur. Kelime sayısını normalize edilmiş Türkçe tokenizasyon kuralıyla sunucuda hesapla; metin zorluk/yaş bandı metadata tut. Admin CRUD ve reviewer izinleri uygula. **Kabul:** Yayınlanmış metin update 409; eski denemeler eski sürüme bağlı kalır.

### F2-02 — Okuma oturumu ve süre
**Prompt:** ReadingAttempt state machine (created, running, paused, submitted, finalized, abandoned) oluştur. Serbest, rehberli, tekrar, isteğe bağlı tempo, tarama modlarını API ve üç istemcide uygula. Aktif okuma süresinden pause/background çıkar; monotonic client timing ile server plausibility kontrolü kullan. **Kabul:** Arka plana geçiş süreyi şişirmez; negatif/uygunsuz süre reddedilir.

### F2-03 — Anlama soruları ve finalize
**Prompt:** Soru bankası, cevap kaydı, finalization transaction ve idempotency uygula. WPM = wordCount*60000/activeMs; comprehension = correct/validQuestions. Skor ve cevap anahtarı server-side. `POST /v1/reading-attempts/:id/finalize` tekrarında tek sonuç döndür. **Kabul:** Paralel finalize yarışında tek kayıt; değişen içerik versiyonu hata verir.

### F2-04 — Başlangıç testi
**Prompt:** Yaş bandına ve seviyeye uygun eşdeğer metin havuzundan test oluştur; assessment version, attempt, score breakdown kaydet. Sonuç ekranında hız ve anlama ayrı; klinik/zekâ etiketi yok. 6–8 yaşa hız baskısı gösterme. **Kabul:** Aynı metin tekrarına bağlı yapay gelişim iddiası yok; assessment sürümü izlenebilir.

## F3 — Egzersiz motoru
### F3-01 — Sürümlü Exercise DSL
**Prompt:** ExerciseDefinition(code, category, version, configSchema) ve ExerciseSession(seed, status, idempotencyKey) kur. JSON Schema doğrulaması, seeded deterministic generator, event şeması, server validation ve versiyonlu scoring adapter oluştur. Seed'i sunucu verir; istemci sonucu tek başına otorite değildir. **Kabul:** Aynı seed+version+config aynı görevi üretir; farklı seed için test var.

### F3-02 — İlk 12 oyun
**Prompt:** Ortak ExerciseShell üzerinde şu oyunları sırayla uygula: hedef harfi bul, benzer sembol, sayı matrisi, görsel eşleştirme, farklı olanı bul, renk-kelime çatışması, hedefe odaklanma, dikkat değişimi, kelime dizisi hatırlama, görsel konum belleği, örüntü tamamlama, yönerge takibi. Her oyun için config schema, generator, validator, scoring, practice/test modu, erişilebilir alternatif ve mobil dokunma davranışı ekle. **Kabul:** Her oyun için en az 5 unit case, yanlış tıklama/timeout/retry senaryosu ve cihazlar arası determinism testi var.

### F3-03 — Event tracking ve oturum sonlandırma
**Prompt:** ExerciseEvent elapsedMs, eventType, redacted payload, session ordering ve anti-replay kontrolü uygula. Offline olaylar draft statüsünde kalır; sync sonrası server doğrulaması. Aynı finalize idempotent. Analitik event sözlüğü oluştur. **Kabul:** Duplicate event puan artırmaz; PII event içine yazılmaz.

### F3-04 — Kalan 12 egzersiz
**Prompt:** Süreli metin okuma, rehberli tekrar, kelime tanıma, cümle tamamlama, ana fikir, çıkarım, paragraf sıralama, bilgi tarama, sıra hatırlama, kısa metin özeti, çeldirici altında hatırlama, odaklı okuma oturumu için içerik/ölçüm arayüzlerini tamamla. Serbest metin özeti otomatik puanlanacaksa insan incelemesi veya güvenilir rubrik olmadan kesin skor üretme. **Kabul:** 24 egzersizin katalog kaydı ve erişilebilir alternatifleri mevcut.

## F4 — Plan ve analitik
### F4-01 — Kural tabanlı adaptasyon
**Prompt:** LearningPlan ve PlanItem üretimini rulesetVersion ile uygula. Yaş bandı, anlama, tekrar, görev doğruluğu ve çalışma sıklığına göre öneri üret. Anlama düşüşünde hızı artırmaya zorlama. Kurallar config üzerinden sürümlü, açıklanabilir ve test edilebilir olsun. **Kabul:** Aynı girdiye aynı sürümde aynı plan; geriye dönük sonuçlar değişmez.

### F4-02 — Metrik hesaplama ve kohort
**Prompt:** MetricSnapshot hesaplayıcıları oluştur. WPM, comprehension, görev doğruluğu, reaction time ve tamamlama oranını ayrı sakla. Metin difficulty/ageBand/contentVersion/mode üzerinden cohortKey tanımla; uyumsuz seviyeleri tek çizgide gelişim diye kıyaslama. **Kabul:** Karşılaştırılamayan veri için UI uyarısı ve API metadata var.

### F4-03 — Öğrenci ve veli raporları
**Prompt:** Web/Android/iOS üzerinde okuma hızı ve anlama için ayrı grafikler, haftalık çalışma, beceri kırılımı, plan ilerlemesi ve açıklayıcı boş veri durumları oluştur. Guardian erişimini ownership ile sınırla. **Kabul:** Sıfır veri, az veri, çok veri ve izin iptali testleri geçer.

## F5 — Aile ve kurum
### F5-01 — Guardian yönetimi
**Prompt:** GuardianLink davet/bağlama/onay/iptal akışını uygula. Bir çocuk birden fazla yetkili guardian'a bağlanabilir; görünürlük consent purpose'a bağlıdır. **Kabul:** Yetkisiz guardian 403/404; iptal sonrası rapor erişimi yok.

### F5-02 — Organization ve sınıflar
**Prompt:** Organization, OrganizationMember, Classroom, Enrollment tablolarını kur; ORG_OWNER ve TEACHER yetkilerini kaynak bazında uygula. Sınıf listesi, öğrenci atama ve teacher assignment UI oluştur. Her sorguda organization scope uygula. **Kabul:** Tenant dışı learner ID ile erişim 403/404; cross-tenant integration testleri var.

### F5-03 — Öğretmen ödev ve rapor ekranları
**Prompt:** Sınıfa veya öğrenciye plan/egzersiz atama, son tarih, tamamlama durumu, toplu rapor ve export için API+web panel oluştur. Çocuk verisini minimum göster, export audit tut. **Kabul:** Teacher yalnızca yetkili sınıfları görür; export role scoped.

## F6 — Abonelik, operasyon ve yayın
### F6-01 — Entitlement ve ödeme adapter
**Prompt:** Plan, Subscription, Entitlement modelleri ve provider-agnostic billing adapter kur. Free/individual/family/institution özellik sınırları; webhook imza, event dedupe, transactional entitlement ve audit uygula. Apple/Google in-app purchase gereksinimleri için platform bazlı ayrı adapter noktaları oluştur; kesin provider seçimi ADR beklesin. **Kabul:** Aynı webhook iki kez geldiğinde tek hak; iptal/yenileme tutarlı.

### F6-02 — Bildirim, gözlemlenebilirlik, DR
**Prompt:** Opt-in hatırlatma tercihleri, kuyruk worker, log/metric/trace, health/readiness, alert, Postgres backup/restore runbook ve retention policy ekle. PII redaction ve requestId uçtan uca. **Kabul:** Restore testi, failed job retry, alarm senaryosu belgeli.

### F6-03 — Release hardening
**Prompt:** Web production build, Android internal test, iOS TestFlight hazırlığı; KVKK/çocuk gizliliği, privacy manifest/izinler, store billing, accessibility, rate limiting, OWASP ASVS kontrollerini checklist'e bağla. API p95 <400ms ve %99.5 pilot availability hedefleri için ölçüm planı oluştur. **Kabul:** Release blocker listesi sıfırlanmadan yayın yok.

## F7 — Pilot ve kalite
### F7-01 — Kontrollü pilot
**Prompt:** 9–12 yaş pilotu için uzman onaylı içerik, veli izinleri, anonimleştirilmiş telemetry, ön-test/son-test ve mümkünse karşılaştırma grubu protokolü hazırla. Eşdeğer metinleri kullan, test-tekrar etkisini kaydet. KPI dashboard: onboarding completion, W1 engagement, W4 retention, crash/error, comprehension trend. **Kabul:** Raporlar yalnızca desteklenen çıkarımları yapar; klinik iddia içermez.

### F7-02 — Kalibrasyon ve optimizasyon
**Prompt:** Pilot verilerinden zorluk eşikleri, süre sınırları ve erişilebilirlik sorunlarını analiz et. Her değişikliği versioned ruleset/content ile yayımla; eski sonuçları yeniden yazma. Üç platformda regression ve performans testlerini çalıştır. **Kabul:** Önce/sonra karar kaydı, test kanıtı ve rollback planı var.

## Genel Definition of Done
- OpenAPI güncel ve drift yok.
- Unit/integration/E2E sonuçları raporlandı; başarısızlar saklanmadı.
- RBAC, ownership, tenant isolation, idempotency testleri var.
- Çocuk verisi/consent ve audit akışları kontrol edildi.
- WCAG 2.2 AA hedefi ve mobil accessibility smoke kontrolleri yapıldı.
- Migration, rollback/forward ve veri kaybı riski belgelendi.
- Loading/empty/error/offline senaryoları işlendi.
- README ve çalıştırma komutları güncellendi.

## Önerilen uygulama sırası
F0-01 → F0-02 → F0-03 → F1-01 → F1-02 → F1-03 → F1-04 → F1-05 → F1-06 → F1-07 → F1-08 → F2 → F3 → F4 → F5 → F6 → F7.
