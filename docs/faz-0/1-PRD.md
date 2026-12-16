# OdakOkur V1 – Kapsam (PRD)

Tarih: 15.12.2026 · Durum: taslak, açık kararlar 8. bölümde

Bu klasör, platform ve kapsam konularında `TEKNIK_ANALIZ.md`, `GELISTIRME_PLANI.md` ve prompt paketinin yerine geçer. Onlardaki Next.js, Kotlin ve SwiftUI kararları artık geçerli değildir.

## 1. Kararlar

| Konu | Karar | Kaynak |
|---|---|---|
| Mobil | Flutter (mevcut `app/`) | Ürün sahibi |
| Backend | NestJS, modular monolith | Ürün sahibi |
| Veri | PostgreSQL + Prisma | Ürün sahibi |
| Cache / kuyruk | Redis | Ürün sahibi |
| Giriş | E-posta, Google, Apple | Ürün sahibi |
| Senkronizasyon | API üzerinden | Ürün sahibi |
| Web | V1 dışında | Ürün sahibi |
| Hesap | İsteğe bağlı, yalnızca yetişkin açar | Öneri |
| Çalışma biçimi | Önce cihaz: internet ve hesap olmadan çalışır | Öneri |
| E-posta girişi | Şifre; doğrulama ve sıfırlama kodu e-postayla | Ürün sahibi |
| İçerik | Sunucuda sürümlü; uygulama çevrimdışı çalışmak için kendi kopyasını taşır | Ürün sahibi |

**Web istisnası:** Google Play, hesap açılan uygulamalardan hesap silme için bir web bağlantısı ister. Bu yüzden V1'de web uygulaması yok, ama iki sayfa var: gizlilik politikası ve hesap silme.

## 2. Amaç

Dikkat alıştırmaları ve ölçülü hız çalışmalarıyla, anlamayı düşürmeden daha akıcı okumayı öğretmek.

V1'in sunucuyla eklediği değer: telefon değişince ilerleme kaybolmaz, bir veli birden çok çocuğun ilerlemesini tutabilir.

## 3. Kullanıcılar

| Kullanıcı | Hesabı | Yapabildiği |
|---|---|---|
| Misafir | Yok | Uygulamanın tamamı; veri cihazda kalır |
| Veli | Var | Çocuk profilleri açar, onay verir ve geri çeker, veriyi indirir ve siler |
| Yetişkin okur | Var | Kendi profiliyle çalışır |
| Çocuk (18 yaş altı) | Yok | Velinin açtığı profille çalışır; e-postası istenmez |

## 4. V1 kapsamı

### Hazır
Altı bölgeli öğrenme dünyası, günlük antrenman, beş dikkat oyunu, iki hız çalışması, 42 metin (taslak), gelişim ekranı, ses, açık ve koyu tema.

### Eklenecek

| No | Gereksinim | Kabul koşulu |
|---|---|---|
| V1-01 | Misafir kullanım | Hesap açmadan hiçbir özellik kapanmaz |
| V1-02 | E-posta, Google ve Apple ile giriş | Giriş ekranı yetişkin kapısının arkasındadır; 18 yaş altı bandı hesap açamaz |
| V1-03 | Birden çok profil | Profiller birbirinin kaydını ve aşamasını görmez |
| V1-04 | Veli onayı | Onay olmadan çocuk kaydı sunucuya gitmez |
| V1-05 | Senkronizasyon | Aynı kayıt iki kez gönderilince tek kayıt oluşur; uçak modunda yapılan çalışma sonra gider |
| V1-06 | Misafir verisini hesaba taşıma | Kullanıcı seçer; mevcut yıldız ve aşamalar korunur |
| V1-07 | Veri indirme | JSON dosyası hesaptaki bütün kişisel verileri içerir |
| V1-08 | Profil ve hesap silme | Uygulamadan ve web sayfasından başlatılır; erişim hemen kapanır |
| V1-09 | Onayı geri çekme | Senkronizasyon hemen durur, sunucudaki çocuk verisi silinir |
| V1-10 | Yalıtım | Başka hesabın profil kimliğiyle yapılan istek 403 döner |

### V1 dışında
Kurum, sınıf ve öğretmen rolleri; abonelik ve ödeme (satış kararı verilene kadar); yönetim paneli; bildirim; sesli okuma; üçüncü taraf analitik; reklam; liderlik tablosu; web uygulaması.

## 5. Değişmeyen ürün kuralları

1. Okuma hızı ve anlama ayrı gösterilir, tek puanda birleştirilmez.
2. 6–8 yaşta okuma hızı hiçbir yerde gösterilmez.
3. Yıldızlar hıza değil anlamaya ve hatasızlığa verilir.
4. Tekrar okumalar ve tempolu çalışmalar gelişim grafiğine girmez.
5. Farklı düzeydeki metinlerin hızları aynı grafikte birleştirilmez.
6. Klinik iddia yoktur: "dikkat alıştırması" denir; tanı, tedavi veya zekâ yorumu yapılmaz.
7. Yayınlanan metin değişmez; düzeltme yeni kimlikle (`orman-v2`) çıkar.

## 6. Ana akışlar

- **Misafir:** yaş bandı → antrenman → sonuç cihaza yazılır.
- **Veli:** yetişkin kapısı → giriş → aydınlatma metni → çocuk profili → ayrı açık rıza → senkronizasyon.
- **Yeni telefon:** giriş → profil seçimi → kayıtlar iner → kaldığı yerden devam.
- **Bağlantı yok:** çalışma sürer, kayıtlar sırada bekler, bağlantı gelince gider.

## 7. Başarı ölçütleri

Hedef sayılar pilotta belirlenir. Ölçümler sunucudaki kayıtlardan toplu çıkarılır, üçüncü taraf analitik eklenmez. Misafirler bu ölçümlere girmez.

- Dört hafta sonra karşılaştırılabilir metinlerde anlama korunurken hız değişimi
- Haftada en az üç gün antrenman yapan profil oranı
- Kaybolan veya çift yazılan senkronizasyon kaydı: 0

## 8. Açık kararlar

| No | Karar | Önerim | Neyi bekletir |
|---|---|---|---|
| A1 | Hesap isteğe bağlı mı? | Evet; Apple da hesap gerektirmeyen özelliklerde girişi zorunlu tutmamayı ister | Faz 1 mobil |
| A3 | 13–17 yaş kendi hesabını açabilir mi? | V1'de hayır | Onay akışı |
| A4 | Sunucu hangi ülkede? | Türkiye; yurt dışına aktarım yükünü azaltır | Canlıya çıkış |
| A5 | Veli doğrulaması ne kadar güçlü? | E-posta doğrulaması ve beyan; avukat onaylamalı | Canlıya çıkış |
| A6 | Mağaza hedef yaşı ve Apple Kids kategorisi | Avukat ve mağaza kuralları incelemesinden sonra | Mağaza başvurusu |
| A7 | Veri sorumlusu kim (şahıs veya şirket)? | – | Aydınlatma metni |
| A8 | Son marka adı | – | Mağaza başvurusu |
| A9 | Metinleri kim inceleyecek? | Sınıf öğretmeni veya okuma uzmanı | Mağaza başvurusu |

## 9. Sonraki fazlar

| Faz | İş | Bitti sayılır |
|---|---|---|
| 1 | Backend: giriş, profil, onay, içerik, oturumlar, gelişim | `backend/` testleri geçer |
| 2 | Mobil kayıt dönüşümü ve senkronizasyon | V1-05 ve 06 iki cihazda doğrulanır |
| 3 | Hukuk ve içerik incelemesi, mağaza hazırlığı, pilot | A4–A9 kapanır |
