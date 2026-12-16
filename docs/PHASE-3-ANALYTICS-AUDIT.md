# Faz 3 ölçüm denetimi

Tarih: 2026-12-15. Bu turda kod ve şema değiştirilmedi.

Kaynak: `reading_sessions`, `exercise_sessions`, `content_versions`, `content_questions`, `exercises` ve bunları okuyan `reading`, `exercises`, `progress`, `gamification`, `learning-plans` modülleri. Flutter tarafı `app/lib/store.dart`, `reading.dart`, `activity.dart`, `progress.dart`.

Faz 2 mobil entegrasyonu yazılmadı. Uygulamada hesap, HTTP istemcisi, yerel kuyruk ve senkron yöneticisi yok. Ölçümler hâlâ `shared_preferences` içindeki `attempts` ve `games` listelerinde. Backend oturum kabul ediyor; telefon bu oturumları göndermiyor. Faz 3, ölçülmemiş alanı puanlamadan önce bu gerçeğe uyar.

Klinik yorum, tanı ve zekâ ifadesi üretilmeyecek. Bu belgede de yok.

## 1. Mevcut veri kaynakları

Ham okuma satırı `reading_sessions`:

| Alan | Anlamı |
|---|---|
| `learnerId` | Profil. Başkasının kimliği `FORBIDDEN`. |
| `contentVersionId` | Metin sürümü. Kelime sayısı, düzey ve bölge buradan gelir. |
| `idempotencyKey` | Aynı gönderimin ikinci kaydını engeller. |
| `startedAt`, `completedAt` | `timestamptz`. Gün kovası `Europe/Istanbul`. |
| `activeMs` | Duraklama ve arka plan hariç süre. 1 … 4 saat. |
| `answers` | Şık indisleri. Soru sayısıyla aynı uzunlukta olmak zorunda. |
| `comprehensionCorrect`, `comprehensionTotal` | Sunucunun saydığı doğru ve soru adedi. |

WPM ve anlama yüzdesi satırda durmaz. `wordsPerMinute` ve `comprehension` (`backend/src/modules/reading/scoring.ts`) okunurken hesaplanır. Aynı fonksiyonlar `GET /api/v1/progress/reading` içinde de kullanılır. İstemciden gelen WPM kabul edilmez; `ValidationPipe` tanınmayan alanı reddeder. Karşılaştırılacak ikinci bir WPM yoktur.

Kurallar, uygulama `Attempt` ile aynıdır:

- WPM = `wordCount * 60000 / activeMs`, yuvarlanır.
- 10’un altı veya 700’ün üstü ölçüm dışıdır: `wpm` null.
- `AGE_6_8` bandında WPM hiç gösterilmez; null yazılır.
- Sıfır süre oturum olarak yazılamaz (`activeMs` en az 1).
- Yıldız hıza değil anlamaya bağlıdır: %100 → 3, %50 ve üstü → 2, altı → 1.
- `repeat`, satırda yoktur. Aynı metnin ilk tamamlanışı `completedAt` sırasına göre bulunur; sonrakiler tekrar sayılır ve `progress/reading` grafiğine girmez.

Anlama yüzdesi `round(doğru * 100 / toplam)`. Boş cevap yoktur: quiz bir şık seçmeden ilerlemez, sunucu da eksik diziyi reddeder. Yanlış sayı = toplam − doğru. Toplam 0 ise bugünkü `comprehension` bölme yapar; böyle bir oturum sorusu olmayan sürümle teorik olarak yazılabilir. Bu, “ölçüm yok” ile “%0” ayrımının eksik olduğu yerdir.

Ham egzersiz satırı `exercise_sessions`: `learnerId`, `exerciseVersionId`, isteğe bağlı `contentVersionId`, `stage`, `errors`, `activeMs`, zamanlar, `idempotencyKey`. Doğru sayısı, görev sayısı, atlanan görev, tepki süreleri ve gecikmeli hatırlama yoktur.

Katalog (`rules.ts`), sürüm 1:

| Kod | Kategori | Saklanan sonuç |
|---|---|---|
| `NUMBER_TABLE`, `COLOR_TRAP`, `ODD_ONE_OUT` | `ATTENTION` | Hata, aşama 1–5, süre |
| `LETTER_FIND` | `ATTENTION` | Aynı; harita durağına bağlanabilir |
| `LIGHT_SEQUENCE` | `MEMORY` | Hata, aşama, süre. Yalnızca anında dizi. |
| `WORD_HUNT`, `ORDERING` | `LANGUAGE` | Hata, süre, metin zorunlu. Dikkat sayılmaz. |
| `PACED_READING`, `WORD_GROUPS` | `SPEED` | Süre. Yıldız yok (`starErrors` null). Akıcılık sayılmaz. |

Yıldız, hata eşiğinden gelir: 0 hata → 3, en çok 2 hata → 2, fazlası → 1. Bu bir doğruluk yüzdesi değildir. Görev adedi kaybolmuştur. Dikkat doğruluğu = doğru / görev bu tablodan üretilemez.

Flutter oyun kabuğu (`activity.dart`) her cevapta yalnızca hatayı artırır. Tur uzunluğu, doğru sayısı ve tepki anı `GameResult` içine yazılmaz. Hız çalışması hata alanına 0 koyar; bu “hatasız dikkat” değildir.

Soru zorluğu yok. `content_questions` yalnız `position`, `prompt`, `options`, `answer` tutar. Düzey, metnin `contents.level` değeridir (1–3).

Çalışma alışkanlığı bugün türetilir, ayrı tablo değildir:

- `GET /api/v1/progress/overview?learnerId=` — bugün, hedef, bu hafta, toplam süre, okuma ve egzersiz adedi, seri, güncel düzeyin son ilk okuması.
- `GET /api/v1/progress/daily` — son 30 takvim günü. Çalışılmayan gün `activeMs: 0`. Bu sıfır, başarı puanı değildir.
- `GET /api/v1/progress/weekly` — son 12 hafta.
- `GET /api/v1/learning-plans/today` ve `/weekly` — ısınma, okuma, hız adımı ve son 7 günde hedefe ulaşma.
- `GET /api/v1/gamification/summary` — bölge ve durak yıldızları, kabul edilmiş oturumlardan. Ödül tablosu yok.

Gün sınırı bütün profiller için `Europe/Istanbul`. Anlar UTC `timestamptz` olarak durur. Seri, bugün çalışılmadıysa dünden devam eder; ara gün ceza puanına dönüşmez.

Assessment modülü, `assessment_sessions` ve analitik modülü yoktur. Redis ölçüm tutmaz.

## 2. İstenen ölçümün veri karşılığı

| Alan | Durum |
|---|---|
| Kelime, etkin süre, düzey, sürüm | Var. WPM sunucuda, ham süreden. |
| Oturumun tamamlanması | Yalnızca bitmiş oturum yazılır. Yarım okuma satırı yok. Ayrı “yarım kaldı” metriği uydurulmayacak. |
| Tekrar okuma | Türetiliyor, saklanmıyor. İlk okuma grafiği bunu kullanıyor. |
| İstemci WPM ile karşılaştırma | İstemci WPM saklanmıyor ve kabul edilmiyor. Tek kaynak sunucu formülü. |
| Çok kısa veya aykırı hız | Zaten null. Analize “yok” olarak girmeli, 0 olarak değil. |
| Anlama: doğru, yanlış, yüzde, düzey | Doğru ve toplam var. Yanlış ikisinin farkı. Yüzde türetilir. |
| Boş cevap | Toplanmıyor. Ayrı boş sayısı gösterilmeyecek. |
| Soru zorluğu | Yok. Düzey karşılaştırması metin düzeyine göre yapılabilir, soru zorluğuna göre değil. |
| Hiç soru yok | Ayrılmamış. Yüzde 0 yazılmamalı; hesaplayıcı `total = 0` için ölçüm yok dönmeli. |
| Sesli okuma doğruluğu | Ses kaydı, kelime hizalama, atlanan veya eklenen kelime yok. Metrik üretilmeyecek ve ekranda “ölçülmüyor” dışında durmayacak. |
| Dikkat doğruluğu | Görev ve doğru sayısı yok. Hata ve yıldız var. Yüzde uydurulmayacak. |
| Hafıza | Yalnızca `LIGHT_SEQUENCE` hata ve aşama. Sunulan öge sayısı yok. Gecikmeli hatırlama yok; puanı yazılmayacak. |
| Tepki süresi | Hiçbir ham tepki saklanmıyor. Ortalama, medyan ve aykırı filtre üretilmeyecek. |
| Alışkanlık | Süre, aktif gün, hedef ve seri mevcut progress uçlarında var. Ara gün başarıyı düşürmez. |

## 3. Eksik uçlar

Aşağıdakiler yoktur. Örnek gövde (`averageWpm: 185` gibi) sözleşme değildir. Yeni uçlar mevcut zarfı kullanır: `{ success, data, meta }`. Yetki, diğer uçlardaki gibi `learnerId` sahibi olmayan istekte `FORBIDDEN`.

| Uç | Karar |
|---|---|
| `GET /api/v1/analytics/overview` | Eklenebilir. Süre ve sayı için progress ile aynı ham satırlar. Ortalama WPM yalnızca ilk okuma ve geçerli hız. Anlama ortalaması ayrı. İkisi tek “başarı” olmaz. |
| `GET /api/v1/analytics/reading` | Eklenebilir. Düzey filtresi şart. Tekrar ayrı liste. 10–700 dışı ve 6–8 yaş hızı null. |
| `GET /api/v1/analytics/comprehension` | Eklenebilir. `comprehensionTotal = 0` ölçüm yok. |
| `GET /api/v1/analytics/attention` | Hata, oturum sayısı, kod ve aşama. Doğruluk yüzdesi alanı yok, null ile doldurulmaz. |
| `GET /api/v1/analytics/memory` | Yalnızca `LIGHT_SEQUENCE` hata ve aşama. Gecikmeli alan yok. |
| `GET /api/v1/analytics/reaction` | Uç açılmayacak. Veri yok. |
| `GET /api/v1/analytics/consistency` | `progress/daily` ve `weekly` ile büyük ölçüde aynı. Yeni hesap yazılırsa tek fonksiyon paylaşılır. İkinci formül yasak. |
| `GET /api/v1/analytics/trends` | Yeterli örnek yoksa trend yok. Tek oturum ve tek uç değer “gelişti” demez. |
| `GET /api/v1/analytics/history` | Ham oturum listeleri zaten `GET /reading/sessions` ve `GET /exercises/sessions`. İkinci kopya tablo açılmaz. |

Filtre olarak `learnerId` bugün de zorunlu. `from`, `to`, `period`, `contentLevel`, `exerciseType` bu uçlarda yok. `period` için gerçek değerler ancak `LAST_7_DAYS`, `LAST_30_DAYS`, `LAST_90_DAYS`, `ALL` olabilir. Gün sınırı İstanbul saatidir.

`progress/overview` son 7 veya 90 günü ve anlama ortalamasını vermez. `progress/reading` dönem filtresi vermez, noktaları düzeyle etiketler. Analitik bu boşluğu doldurur; progress formüllerini kopyalayıp değiştirmez.

## 4. Eksik mobil ekranlar

`ProgressView` dört sekmeden biridir. Tasarım: düzey seçici, anlama çubukları, hız çubukları, dikkat oyunu kartları. Boş düzeyde “Bu seviyede henüz sonuç yok…” yazar. Ölçümsüz günü %0 yapmaz. Ağ çağrısı yok.

Olmayan bölümler: 7/30/90/tümü, çalışma süresi özeti, hız ile anlamanın birlikte cümlesi, hafıza, alışkanlık grafiği, yükleniyor ve çevrimdışı hali. Hafıza ve tepki için yeni kart açılmaz; veri yoktur. Sesli okuma doğruluğu satırı açılmaz.

Ekran baştan çizilmeyecek. Çubuklar ve mevcut tipografi kalır. API bağlamak Faz 2 oturumu ve `learnerId` olmadan mümkün değildir. Gelişim sekmesi, hesap yokken bugünkü yerel listeyi göstermeye devam etmelidir.

## 5. Veri kalitesi riskleri

- Canlı formül değişirse eski ekrandaki WPM de değişir. `wordsPerMinute` yorumu “pilot verisiyle kalibre edilmeli” diyor. Sınır (10–700) değişirse geçmiş sessizce yeniden yazılmış olur. Ham `activeMs` ve `wordCount` kalır; gösterilen hız kalmaz. Algoritma sürümü hiçbir satırda yok.
- `comprehension` toplam 0’da bölme hatasına açık. Yüzde, doğru sayısıyla birlikte sunulmazsa hız artışı tek başarı gibi okunur. Progress grafiği ikisini ayrı çizer; analitik de ayrı tutmalı.
- Tekrar bayrağı türetilir. Geç gelen çevrimdışı kayıt, ilk okumayı değiştirebilir. Bu kasıtlıdır (`reading.service` yorumu). Analitik aynı sorguyu kullanmalı, kendi “ilk okuma” tanımını yazmamalı.
- Dikkat yüzdesini hata sayısından türetmek yanlış olur. Beş görevde iki hata ile iki görevde iki hata aynı satırda ayırt edilmez.
- Hız çalışmasındaki `errors: 0` dikkat veya hafıza başarısı değildir.
- Kelime avı ve sıraya koy dil durağdır. Dikkat ortalamasına karışırsa bölüm şişer.
- Farklı düzeylerin WPM değeri yan yana ortalamaya girerse eğilim yalan söyler. Progress bunu düzeyle ayırıyor.
- `daily` içindeki 0 milisaniye, o gün başarısızlık değildir. Trend gün serisine bu sıfırları başarı diye koymamalı.
- Tek oturum, tek yüksek WPM ve 6–8 yaşta gizli hız “gelişim” cümlesi kuramaz.
- Flutter sonucu sunucuya gitmeden analitikte görünmez. İki hesap bugün çelişebilir; çelişkide sunucu esastır ama telefon henüz sunucuyu çağırmaz.
- Çocuk profilinde onay geri çekilince okuma ve egzersiz satırları silinir. Analitik de boşalır. Ham veri bu silmede durmaz; KVKK geri çekmesi budur. Yeni bir ölçüm tablosu da aynı silmeye bağlanmalıdır, aksi halde onay kalkınca ölçüm kalır.
- İstanbul gün sınırı, yurt dışı profil için kayabilir. Ayrı saat dilimi sütunu yok. Faz 3 bunu değiştirmeyecek.

## 6. Şema kararı

Yeni tablolar açılmayacak: `assessment_sessions`, `assessment_results`, `assessment_metric_results`, `reading_metrics`, `attention_metrics`, `memory_metrics`, `reaction_metrics`, `daily_progress`, `weekly_progress`, `metric_definitions`.

Gerekçe: ham sonuç zaten oturum satırında. Oyunlaştırma ve progress de türetiyor. Kopya tablo, ham satırla sessizce ayrışır. Günlük tablo, İstanbul sınırı düzelirse eski kovayı yanlış dondurur. Tepki ve sesli doğruluk tablosu, ölçülmeyen veri için çekmece olur.

Tek hesap yeri `scoring.ts` ve progress’teki gün toplamı kalır. Analitik modülü bunları çağırır, formülü yeniden yazmaz. Algoritma adı kodda sabitlenir: okuma hızı ve anlama `reading-1`, egzersiz yıldızı `exercise-stars-1`. Formül değişince yeni fonksiyon ve yeni ad eklenir; eski fonksiyon silinmez. Geçmiş oturumlar, sürüm sütunu eklenene kadar `reading-1` ile okunur. Sürüm sütunu ancak formül gerçekten değişecekse eklenir. O migration yalnızca nullable kolon ekler, satır silmez, geri almak kolonu düşürmek olur.

Dikkat yüzdesi istenirse önce `exercise_sessions` üzerine nullable `correctCount` ve `taskCount` eklenir ve oyun kabuğu bunları göndermeye başlar. Eski satırlar null kalır ve yüzde hesabına girmez. Bu, Faz 2 egzersiz DTO’su bağlanmadan yapılmaz. Şu anki hata sayısı yüzdeye çevrilmez.

Gecikmeli hafıza ve tepki süreleri için kolon eklenmez. Özellik yazılınca ham dizi ayrı alanda tutulur; özet ondan hesaplanır.

## 7. Geliştirme sırası

1. Bu denetim.
2. Saf hesaplayıcı testleri: mevcut `wordsPerMinute`, `comprehension`, gün toplamı ve seri. Yeni davranış yalnız şunlar: toplam soru 0 → ölçüm yok; geçerli WPM azsa trend yok; tekrar ve düzey karışmaz; 6–8 yaş hızı ortalamaya girmez. Migration yok.
3. `analytics` modülü, zarf ve `learnerId` kontrolüyle overview, reading, comprehension, trends. Attention ve memory yalnızca hata, adet, kod ve aşama döner. Reaction ucu yok. Tutarlılık, progress fonksiyonunu kullanır.
4. Trend cümleleri ölçülü kalır: hız arttı ve anlama duruyor; hız arttı anlama düştü; anlama yükseldi; veri az. “Kesin gelişim”, zekâ, disleksi ve bozukluk yok.
5. Flutter Gelişim sekmesi ancak Faz 2 oturumu ve seçili profil varsa bu uçlara bağlanır. Bağlanana kadar yerel çubuklar kalır. Yeni kartlar mevcut kart düzenine eklenir.
6. Dikkat ve hafıza yüzdesi, görev sayıları toplanmaya başladıktan sonra ayrı dilim olur.

Android ve iOS derlemesi, Gelişim sekmesi değişmeden tamamlandı sayılmaz. Bu turda derleme çalıştırılmadı; kod değişmedi.

## 8. Faz 3 kapıları

| Kapı | Şu an |
|---|---|
| Okuma hızı | Sunucu formülü ve progress grafiği var. Dönem ortalaması ve trend yok. |
| Anlama | Oturum yüzdesi var. Dönem ortalaması yok. Toplam 0 ayrılmıyor. |
| Okuma doğruluğu | Veri yok. Gösterilmeyecek. |
| Dikkat | Hata ve yıldız var. Yüzde yok. |
| Hafıza | Yalnızca ışık sırası hata ve aşama. Gecikmeli puan yok. |
| Tepki süresi | Veri yok. Hesaplanmayacak. |
| Günlük ve haftalık süre | `progress/daily` ve `weekly` var. |
| 7, 30, 90 gün | Yok. 30 gün ve 12 hafta var. |
| Geçmiş | Ham oturumlar duruyor. Ayrı ölçüm geçmişi açılmayacak. |
| Yetersiz veri | Flutter boş cümlesi var. API’de trend için yok. |
| Gelişim ekranı API | Bağlı değil. Faz 2 senkronu da yok. |
| Çevrimdışı kuyruk | Yok. Oturum yerelde kalıyor, sunucuya gitmiyor. |
| Profil izolasyonu | Backend oturum uçlarında var. Analitik uçları henüz yok. |
| Derleme ve test | Bu turda yok. Mevcut `scoring.spec.ts` ve `days.spec.ts` hız, yıldız ve gün sınırını zaten sınar. |
