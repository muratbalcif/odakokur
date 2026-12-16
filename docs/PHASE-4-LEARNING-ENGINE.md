# Faz 4 öğrenme motoru

Kural tabanlıdır; yapay zekâ, makine öğrenmesi ve dış servis kullanmaz. Aynı veri, aynı gün ve aynı kural sürümü her zaman aynı planı verir.

**Durum:** Backend tamam. Flutter bağlı değil: hesap, HTTP istemcisi ve senkron (Faz 2) henüz yazılmadı.

## Akış

1. `evaluator.ts` ham oturumlardan ölçümleri çıkarır. Yetersiz veri `null` ve `INSUFFICIENT_DATA` olur, sıfır olmaz.
2. `rules.ts` kuralları çalıştırır; alan ağırlıkları, tempo ve metin düzeyi buradan çıkar.
3. `planner.ts` günü doldurur ve egzersizi seçer.
4. `learning-engine.service.ts` profili, günün planını ve kararları saklar.

Kod `backend/src/modules/learning-engine/` içindedir. Bütün eşikler `ruleset.ts` dosyasındadır; eşik veya kural değişince `version` artırılır, eski kararlar kendi sürümünü korur.

## Kurallar

| Kod | Koşul | Sonuç |
|---|---|---|
| `COMP_001` | Son 3 ilk okumada anlama %60 altında | Okuma ve dil çalışması artar, hız azalır, tempo %10 düşer |
| `COMP_002` | Anlama düşüyor, hız artmıyor | Dil çalışması artar, tempo artmaz |
| `READ_001` | Hız artıyor, anlama düşüyor | Tempo artmaz |
| `READ_002` | Anlama %80 ve üstünde, hız sabit | Tempo %5 artar |
| `PROG_001` | Hız artıyor, anlama yüksek | Tempo %10 artar |
| `ATT_001`, `ATT_002` | Yıldız ortalaması 1,7 altında / 2,6 ve üstünde | Dikkat ağırlığı artar / azalır |
| `MEM_001`, `MEM_002` | Aynı eşikler, ışık sırası | Hafıza ağırlığı artar / azalır |
| `CONS_001` | 7 gün veya daha uzun ara | O gün en çok 5 dakikalık hedef, tempo artmaz |
| `CONS_002` | 14 günde en az 6 gün çalışma | Plan sürer |
| `DATA_001` | 3'ten az ilk okuma | Okumaya ağırlık verilir |
| `LEVEL_001`, `LEVEL_002` | Anlama ortalaması %50 altında / alt düzeyde %80 ve üstünde | Metin bir düzey iner / yaş düzeyine döner |
| `STAGE_001`–`004` | Aynı aşamadaki son sonuçlar | İlk aşama / bir artar / bir azalır / kalır |
| `SEL_001` | Özel kural yok | En uzun süredir yapılmayan seçilir |

- Eğilim için aynı düzeyde altı ilk okuma gerekir. Tekrar okumalar hiçbir ölçüme girmez.
- Birden çok kural tempoyu etkilerse en düşük olan geçerlidir; anlama böylece hız artışını engeller.
- Çalışılmayan her gün bir alanın ağırlığını artırır; güçlü alanlar da hafta içinde plana girer.
- Metin yaş düzeyini aşmaz. 6–8 yaşta hız hiç hesaplanmaz ve hedef tempo verilmez.

## Uçlar

Hepsi `/api/v1/learners/:learnerId/` altındadır, giriş ve profil sahipliği ister. Ayrıntı: `backend/openapi.json`.

| Uç | İş |
|---|---|
| `GET learning-profile` | Son değerlendirme |
| `GET learning-plan` | Bugünün planı; `done` gelen oturumlardan hesaplanır |
| `GET learning-plan/weekly` | Bugün dâhil yedi gün; sonrası öngörüdür, saklanmaz |
| `POST learning-plan/generate` | Planı oluşturur; varsa aynısını döner |
| `POST learning-engine/evaluate` | Yeniden değerlendirir |
| `GET learning-engine/decisions` | Karar geçmişi, sayfalı |
| `GET learning-engine/recommendations` | Sıradaki çalışma ve açıklamalar |

Henüz değerlendirme veya plan yoksa `data` null döner. Açıklamalar `rules.ts` içindeki sabit cümlelerdir.

## Mobil bağlantı sözleşmesi

1. Çevrimdışı oturumlar cihazda bekler, kendi `Idempotency-Key` değeriyle gönderilir.
2. Kuyruk boşalınca `evaluate`, ardından `generate` çağrılır. İkisi de güvenle yeniden denenebilir.
3. Son plan cihazda saklanır ve çevrimdışıyken gösterilir. Uygulama karar hesaplamaz.
4. Gün içinde gelen veri bugünün planını değiştirmez, ertesi günü etkiler.

## Veri koruma

Karar kaydı yalnızca özet sayı ve kod içerir; cevap, metin ve takma ad içermez. Onay geri çekilince, profil veya hesap silinince profil, plan ve kararlar da silinir. Veri indirme bunları içerir.

## Açık işler

- Faz 2 bağlantısı ve dört ekranın (ana sayfa, Oku, Oyunlar, Gelişim) bağlanması.
- Eşiklerin pilot verisiyle ayarlanması.
- Dikkat ve hafıza yüzdesi için oyunların doğru ve görev sayısını kaydetmesi.
- `/learning-plans/today` ve `/weekly` uçlarının mobil bağlantıda kaldırılması.
- Karar geçmişi için saklama süresi; hukuki karar ister.
