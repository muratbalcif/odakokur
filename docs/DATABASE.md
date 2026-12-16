# Veritabanı

Kaynak: `backend/prisma/schema.prisma` ve `backend/prisma/migrations/`.

```mermaid
erDiagram
  users ||--o{ auth_accounts : "Google, Apple"
  users ||--o{ auth_sessions : "oturum"
  users ||--o{ email_codes : "kod"
  users ||--o{ learners : "yönetir"
  learners ||--o{ consents : "veli onayı"
  learners ||--o{ reading_sessions : "okur"
  learners ||--o{ exercise_sessions : "oynar"
  learners ||--o| learning_profiles : "son değerlendirme"
  learners ||--o{ learning_plans : "günün planı"
  learners ||--o{ learning_decisions : "karar geçmişi"
  contents ||--|{ content_versions : "sürüm"
  content_versions ||--o{ content_questions : "soru"
  content_versions ||--o{ reading_sessions : "okunan sürüm"
  content_versions |o--o{ exercise_sessions : "metne bağlıysa"
  exercises ||--|{ exercise_versions : "kural sürümü"
  exercise_versions ||--o{ exercise_sessions : "oynanan sürüm"
```

`audit_logs` hiçbir tabloya bağlı değildir; hesap silinince de kalır ve yalnızca rastgele kimlik içerir.

## Veritabanının koruduğu kurallar

| Kural | Nasıl |
|---|---|
| Aynı oturum iki kez yazılmaz | `UNIQUE(learnerId, idempotencyKey)` |
| Profilin günde tek planı olur | `UNIQUE(learnerId, day)` |
| Yayımlanmış metin ve soru değişmez | Tetikleyici |
| Yetişkin profili 18+, çocuk profili 18 yaş altı | `CHECK` |
| Hesapta tek yetişkin profili | Kısmi tekil indeks |
| Süre, hata ve doğru sayısı geçerli aralıkta | `CHECK` |

## Kararlar

- Çocuğun adı ve doğum tarihi tutulmaz; takma ad ve yaş bandı tutulur.
- Zamanlar `timestamptz` (UTC). Gün sınırı Türkiye saatine göredir.
- Hesap ve profil silme kalıcıdır, hemen uygulanır. `deletedAt` sütunu yoktur: silinmiş çocuk verisi saklanmamalıdır.
- Şifre Argon2id, yenileme belirteci SHA-256, e-posta kodu sunucu sırrına bağlı HMAC özetiyle saklanır.

## Yedek

`npm run test:backup` yerel veritabanını yedekler, ayrı bir veritabanına geri yükler ve satır sayılarını karşılaştırır. Canlı yedekleme düzeni barındırma seçilince kurulacaktır. Yedekten dönülürse, yedekten sonra silinen hesaplar `audit_logs` dışındaki bir kopyadan bulunup yeniden silinmelidir; bu adım henüz yoktur.
