# Mimari

Tek NestJS uygulaması (modular monolith), tek PostgreSQL, tek Redis. Kod `backend/`, mobil uygulama `app/` klasöründedir. Mobil bağlantı Faz 2'dedir.

| Modül | Sorumluluk | Kullandığı modüller |
|---|---|---|
| `identity` | Kayıt, doğrulama, giriş, oturum, şifre | audit |
| `users` | Hesap bilgisi, veri indirme, hesap silme | identity, audit |
| `learners` | Profil, sahiplik denetimi, veli onayı | identity, audit |
| `content` | Metinler, sürümler, sorular | – |
| `reading` | Okuma kaydı, hız ve anlama hesabı | learners, content |
| `exercises` | Egzersiz kuralları ve kayıtları | learners, content |
| `progress` | Günlük, haftalık ve okuma gelişimi | learners, reading hesapları |
| `gamification` | Yıldız, bölge, aşama, rozet | learners, exercises kuralları |
| `learning-plans` | Günün adımları | learners, progress |
| `learning-engine` | Kural tabanlı değerlendirme, plan, karar geçmişi ([ayrıntı](PHASE-4-LEARNING-ENGINE.md)) | learners, progress, reading ve exercises hesapları |
| `audit` | Güvenlik ve profil olayları | – |

## Kurallar

1. Her uç giriş ister; açık uçlar `@Public()` taşır ve testte tek tek listelenir.
2. Profil erişiminin tek kapısı `LearnersService.requireOwned`, yazmanın tek kapısı `requireWritable`'dır (onay ve kilit).
3. Hız, anlama, yıldız, aşama, bölge, rozet saklanmaz; oturumlardan hesaplanır. Aynı ödül bu yüzden iki kez verilemez. Öğrenme motorunun profili, planı ve kararları saklanır.
4. Puan formülleri `reading/scoring.ts` ve `exercises/rules.ts` içindedir; `app/lib/store.dart` ile aynı olmalıdır.
5. Egzersiz kuralları sürümlüdür. Yayımlanmış metin ve kural değişmez, yeni sürüm açılır.

## Redis

Yalnızca istek sınırları için kullanılır. Redis kapalıysa istekler hata alır; sınırsız çalışmaz. Kuyruk V1'de yoktur: e-posta doğrudan gönderilir.

## Bilinçli olarak yapılmayanlar

| Konu | Neden | Ne zaman |
|---|---|---|
| `billing` | Satış kararı, fiyat ve mağaza hesapları yok | V1'de abonelik satılacaksa |
| `notifications` | Firebase projesi yok; çocuğa bildirim ayrıca onay kararı ister | Mobil entegrasyondan sonra |
| `assessments` | Uygulamada ayrı ölçme testi ve tepki süresi oyunu yok; aynı veriyi `progress/reading` verir | Ölçümler tanımlanınca |
| `POST rewards/claim` | Ödül hesaplanıyor, alınacak bir şey yok | Harcanabilir ödül gelirse |
| `POST learning-plans` | Programı kurallar üretiyor | Veli kendi programını yazacaksa |
| `learner_guardians` | Profilin tek yöneticisi var | İkinci veli eklenince |

Bilinen sınırlar kodda `shortcut:` ile işaretlidir.
