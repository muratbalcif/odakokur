# Faz 4 öğrenme motoru denetimi

Tarih: 15.12.2026. Faz 3 denetimindeki (`PHASE-3-ANALYTICS-AUDIT.md`) bulguları tekrar etmez, motoru etkileyen sonuçları yazar.

## 1. Mevcut mimari

- Backend: NestJS modular monolith. Okuma ve egzersiz oturumları ham saklanır; hız, yıldız, aşama, bölge ve günlük program okunurken hesaplanır.
- Flutter: tek `Store`, veriler cihazda. **Hesap, HTTP istemcisi ve senkron yoktur: Faz 2 ve Faz 3 yalnızca belge hâlindedir.**
- `assessment` ve `analytics` modülleri yoktur.

## 2. Kullanılabilir veriler

| Alan | Kaynak | Motor nasıl kullanır |
|---|---|---|
| Okuma hızı | İlk okumalar, aynı düzey | Yalnızca kişinin kendi önceki okumalarına göre |
| Anlama | Doğru / toplam soru | Eşik ve eğilim |
| Dikkat | Dört oyunun yıldızı ve aşaması | Yıldız ortalaması |
| Hafıza | Işık sırası yıldızı ve aşaması | Yıldız ortalaması |
| Devamlılık | Günlük etkin süre | Aktif gün, ara, hedef tutturma |

## 3. Eksik ölçümler

Motor bunları kullanmaz ve yerine değer uydurmaz:

- Dikkatte doğru, atlanan görev ve yüzde
- Hafızada öğe sayısı, yanlış hatırlanan öğe, gecikmeli hatırlama
- Tepki süresi
- Boş cevap (uygulama boş geçmeye izin vermez)
- Soru ve metin için düzeyden ayrı zorluk derecesi
- Yaşa göre hız normu; bu yüzden "yüksek hız" mutlak olarak değerlendirilmez

"Single Choice" ve "Reading Comprehension" ayrı egzersiz değildir: her okumanın sonundaki sorulardır. Plan bunları okuma adımında sayar.

## 4. Zorluğun gerçek karşılığı

`LEVEL_1–5` diye ortak bir ölçek yoktur. Motor var olan üç ölçeği yönetir:

| Ölçek | Aralık | Sınır |
|---|---|---|
| Metin düzeyi | 1–3 | Yaş düzeyini aşmaz, en çok bir düzey altına iner |
| Oyun aşaması | 1–5 | Açılmış aşamayı aşmaz |
| Tempolu okuma hızı | 60–350 kelime/dakika | Bir seferde en çok %10 |

## 5. Veri modeli

Yeni tablolar: `learning_profiles`, `learning_plans`, `learning_decisions`. Ham oturum tabloları değişmez. Profil ölçümlerin kopyası değil, son değerlendirmenin sonucudur.

## 6. API

Altı uç `/learners/:learnerId/` altında yenidir; haftalık plan ayrı uçtur. Var olan uçlar değişmez. `/learning-plans/today` ilk sürümün sabit programıdır; mobil bağlanırken yeni uç kullanılmalı, eskisi kaldırılmalıdır.

## 7. Entegrasyon noktaları

- `learners`: onay geri çekilince profil, plan ve kararlar da silinir.
- `users/me/export`: üç yeni tabloyu da içerir.
- Senkron: mobil, bekleyen oturumları gönderdikten sonra `evaluate` çağırır.
- Flutter: ana sayfa, Oku, Oyunlar ve Gelişim ancak Faz 2 oturumu ve seçili profil varsa bağlanabilir.

## 8. Riskler

- Eşikler pilot verisine dayanmaz; başlangıç tahminidir.
- Hata sayısı oyunun uzunluğunu içermez; yıldız bu yüzden kaba bir ölçüdür.
- 42 metin az: düzenli çalışan biri bir düzeydeki 14 metni kısa sürede bitirir, ilk okuma ölçümü durur.
