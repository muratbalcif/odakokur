# Dikkat ve Hızlı Okuma — Teknik Analiz v1.0
Tarih: 02.11.2026 | Durum: Taslak / karar bekleyen noktalar belirtilmiştir.

## 1. Amaç ve sınırlar
Web, Android, iOS üzerinde yaşa uygun okuma akıcılığı, okuduğunu anlama, dikkat/görsel tarama egzersizleri, gelişim raporu, aile ve kurum yönetimi. Klinik tanı/tedavi iddiası yok. 6–8 yaşta hız yarışması kullanılmaz. Pilot önceliği 9–12 yaş, mimari tüm yaşları destekler.

## 2. Kullanıcı rolleri
- PLATFORM_ADMIN: katalog, içerik yayınlama, destek, sistem raporları; kişisel verilere erişim sınırlı/auditli.
- ORG_OWNER: kurum ve üyelik yönetimi, lisans.
- TEACHER: yetkili sınıf ve öğrencilerine görev atama, sonuçları görme.
- GUARDIAN: bağlı çocuk profillerini ve onaylarını yönetme.
- LEARNER: egzersiz, test, gelişim; yaşa göre sınırlı ayarlar.
- ADULT_LEARNER: kendi profil, abonelik ve sonuç yönetimi.
Bir kişi birden fazla role sahip olabilir; kurum ve aile erişimleri ayrı yetki ilişkileriyle verilir.

## 3. Fonksiyonel gereksinimler
FR-01: E-posta/uygun kimlik sağlayıcısıyla kayıt, oturum, parola sıfırlama, oturum iptali.
FR-02: Yaş bandı, okuma amacı, erişilebilirlik ayarları; çocuk hesabında veli onayı.
FR-03: Başlangıç değerlendirmesi: yaşa uygun metin, süre, sorular; eşdeğer metin havuzundan seçim.
FR-04: Okuma modları: serbest, rehberli, tekrar, isteğe bağlı tempo, tarama; duraklat/devam et.
FR-05: Sorular ve anlama puanı; soru bazında yanıt, içerik sürümü, süre ve koşulların kaydı.
FR-06: Egzersiz oturumları: sunucu tarafından verilen seed, görev sürümü, deneme, hata ve bitiş.
FR-07: Kurallı kişiselleştirme: başarı ve anlama korunmadan hız artışı zorlanmaz.
FR-08: Öğrenci gelişimi; okuma hızı ve anlama ayrı grafikler; karşılaştırılabilir metin uyarısı.
FR-09: Veli çocuk bağlantısı, izin yönetimi, rapor erişimi.
FR-10: Kurum, sınıf, kayıt, öğretmen görevlendirme ve sınıfa görev atama.
FR-11: İçerik editörlüğü: taslak → uzman incelemesi → yayın; immutable sürümler.
FR-12: Abonelik ve haklar; ödeme sağlayıcısı webhook doğrulaması ve idempotency.
FR-13: Veri indirme/silme talebi, açık rıza ve audit.

## 4. İş kuralları
BR-01: Okuma hızı WPM = kelime_sayısı * 60 / aktif_okuma_saniyesi. Arka plan/duraklatma süresi hariç; metin/süre doğrulaması zorunlu.
BR-02: Anlama = doğru_soru / toplam_geçerli_soru. Soru zorlukları farklıysa ağırlıklı ölçüm ayrı sürümlenir.
BR-03: Egzersiz doğruluğu göreve özgüdür; dikkat oyunundan klinik sonuç çıkarılmaz.
BR-04: Farklı zorluktaki metinler doğrudan performans trendinde birleştirilmez; metin seviyesi gösterilir.
BR-05: Öğrencinin bağlı olmadığı kurum/veli başka öğrencinin verisini göremez.
BR-06: Aynı oturumun finalize isteği idempotent; tekrar gönderimde çift puan yok.
BR-07: Yayınlanan içerik geriye dönük değişmez; yeni sürüm açılır.
BR-08: Adaptif seviye yükseltme kuralı yapılandırılabilir ve sürümlüdür; başlangıç eşikleri pilotta kalibre edilir.

## 5. Mimari
İstemciler: Next.js (web), Kotlin/Compose (Android), SwiftUI (iOS). Ortak API sözleşmesi OpenAPI; backend NestJS modüler monolit. Modüller: Identity, Profiles, Consent, Content, Reading, Exercises, Assessment, Plans, Analytics, Organizations, Billing, Audit. PostgreSQL + Prisma; Redis kuyruk/cache/rate limit; S3 uyumlu nesne depolama (opsiyonel ses). Background worker: rapor, bildirim, içerik işleme. API üzerinde RBAC + resource ownership + tenant sınırı. Her veri sorgusunda organization_id veya kullanıcı bağlamı doğrulanır. Domain katmanı framework bağımsız, application use case, infrastructure adapter.

## 6. Veri modeli (çekirdek)
users(id, email, status, created_at)
learner_profiles(id, user_id nullable, age_band, locale, accessibility_json)
guardian_links(id, guardian_user_id, learner_id, consent_id, status)
organizations(id, name, owner_user_id)
organization_members(id, organization_id, user_id, role)
classrooms(id, organization_id, name)
enrollments(id, classroom_id, learner_id, status)
contents(id, kind, age_band, difficulty, status)
content_versions(id, content_id, version, body, word_count, approved_at)
questions(id, content_version_id, kind, prompt, options_json, answer_key)
exercise_definitions(id, code, category, version, config_schema)
exercise_sessions(id, learner_id, exercise_definition_id, seed, started_at, ended_at, status, idempotency_key)
exercise_events(id, session_id, event_type, elapsed_ms, payload_json)
reading_attempts(id, learner_id, content_version_id, mode, active_ms, wpm, comprehension_pct, finalized_at)
assessment_attempts(id, learner_id, assessment_version, status, score_json)
learning_plans(id, learner_id, ruleset_version, created_at)
plan_items(id, plan_id, exercise_definition_id, due_date, status)
metric_snapshots(id, learner_id, metric, value, unit, cohort_key, calculated_at)
consents(id, actor_user_id, subject_learner_id, purpose, version, status, recorded_at)
subscriptions(id, account_scope, provider, external_id, status, period_end)
audit_logs(id, actor_id, action, subject_type, subject_id, occurred_at, metadata_redacted)

İndeksler: unique(session.idempotency_key); unique(content_id,version); unique(organization_id,user_id,role); index(learner_id,finalized_at). Tenant erişimi uygulama katmanında zorunlu, mümkünse PostgreSQL RLS ile savunma derinliği.

## 7. API taslağı (v1)
POST /v1/auth/register | POST /v1/auth/login | POST /v1/auth/logout
GET /v1/me | POST /v1/learners | GET /v1/learners/:id
POST /v1/learners/:id/assessments | POST /v1/assessments/:id/finalize
GET /v1/contents?ageBand=&difficulty= | GET /v1/contents/:id
POST /v1/reading-attempts | POST /v1/reading-attempts/:id/finalize
GET /v1/exercises | POST /v1/exercise-sessions | POST /v1/exercise-sessions/:id/events | POST /v1/exercise-sessions/:id/finalize
GET /v1/learners/:id/metrics | GET /v1/learners/:id/plans
POST /v1/organizations | POST /v1/organizations/:id/classrooms | POST /v1/classrooms/:id/assignments
POST /v1/guardian-links | POST /v1/consents
POST /v1/billing/checkout | POST /v1/billing/webhooks/:provider

Örnek finalize request: {"idempotencyKey":"uuid","answers":[{"questionId":"uuid","choice":"B"}],"activeMs":92000,"clientVersion":"1.0.0"}. Sunucu doğrular, sonuçları hesaplar, sürümlü kaydeder. Hatalar: {"code":"CONTENT_VERSION_MISMATCH","message":"...","requestId":"..."}.

## 8. Güvenlik, gizlilik ve kalite
Çocuklara yönelik hesaplarda onay akışı; varsayılan veri minimizasyonu; TLS, at-rest şifreleme, secrets vault; hassas verileri loglamama; kısa ömürlü access token ve refresh rotasyonu; brute force/rate limit; ödeme webhook imza kontrolü; audit; silme ve saklama politikaları; KVKK ve mağaza politikaları için hukuk kontrolü. WCAG 2.2 AA hedefi, dinamik font, yüksek kontrast, ekran okuyucu, reduced motion, süre uzatma. Ölçüm için cihaz saatine güvenilmez; client monotonic timing + server plausibility checks; offline oturumlar taslak ve sync sonrası doğrulama. SLO hedefi API p95 < 400 ms (önbelleksiz basit okumalar), availability %99.5 pilot hedefi. Bunlar garanti değil hedef.

## 9. Test stratejisi
Unit: skor formülleri, adaptasyon, yetki; Integration: transaction, content version, idempotency; E2E: kayıt→test→okuma→sonuç, veli bağlama, sınıf atama; Security: IDOR, tenant cross-access, token, webhook replay; Mobile: offline/resume, arka plan süre ölçümü, ekran boyutları; Accessibility: klavye, TalkBack/VoiceOver; Pilot: eşdeğer metinler ve anlama korunumu.

## 10. Açık kararlar
Marka adı, sesli okuma ilk sürüm kapsamı, çevrimdışı çalışma seviyesi, ödeme sağlayıcıları, kullanıcıların gerçek yaş doğrulaması, içerik lisansları, uzman inceleme akışı, analitik veri saklama süresi, pilot örneklem büyüklüğü. Bunlar geliştirme öncesi netleştirilmeli.
