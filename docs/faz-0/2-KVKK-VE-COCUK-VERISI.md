# KVKK ve çocuk verisi yaklaşımı

Bu belge tasarım yaklaşımıdır, hukuki görüş değildir. **[Avukat]** işaretli maddeler canlıya çıkmadan doğrulanmalıdır.

## 1. İlkeler

1. Çocuktan e-posta, ad-soyad, doğum tarihi, okul, fotoğraf, ses veya konum istenmez.
2. Onay yoksa çocuk verisi cihazdan çıkmaz. Uygulama misafir olarak çalışmayı sürdürür.
3. Hesabı ve izinleri yalnızca yetişkin yönetir.
4. Reklam ve üçüncü taraf analitik SDK'sı eklenmez.
5. Sonuçlar dikkat eksikliği gibi bir sağlık yorumuna dönüştürülmez.

## 2. Veri envanteri

| Veri | Kimden | Amaç | Saklama (öneri) |
|---|---|---|---|
| E-posta, şifre özeti | Yetişkin | Giriş | Hesap silinene kadar |
| Ad, soyad (isteğe bağlı) | Yetişkin | Hitap | Hesap silinene kadar |
| Google/Apple kullanıcı kimliği | Yetişkin | Giriş | Hesap silinene kadar |
| Profil takma adı | Profil | Profilleri ayırmak; gerçek ad istenmez | Profil silinene kadar |
| Yaş bandı | Profil | Uygun metin, hızın gizlenmesi | Profil silinene kadar |
| Okuma kaydı: metin, süre, doğru sayısı | Profil | İlerleme | Profil silinene kadar |
| Öğrenme profili, günlük plan ve karar geçmişi (özet puan ve kural kodu) | Profil | Kişiye uygun plan | Profil silinene kadar |
| Seçilen şıklar | Profil | Anlama puanı | Profil silinene kadar |
| Oyun kaydı: oyun, aşama, hata, süre | Profil | İlerleme | Profil silinene kadar |
| Onay kaydı | Yetişkin | İspat | Silme sonrası süre **[Avukat]** |
| Oturum | Yetişkin | Güvenlik | 60 gün kullanılmazsa silinir |
| Denetim kaydı | Yetişkin | Güvenlik | 1 yıl |
| IP adresi | Cihaz | Kötüye kullanımı sınırlama | Redis'te en çok 24 saat; kalıcı log'a yazılmaz |

Barındırma sağlayıcısının kendi log'ları da bu tabloya göre ayarlanır.

## 3. Veli onayı

KVKK'da çocuklar için belirlenmiş bir rıza yaşı olduğunu gösteren kaynak bulamadım; ikincil kaynaklar 18 yaş altı için veli onayını en güvenli yol sayıyor. V1 bu yolu izler. Dayanak ve metinler **[Avukat]**.

1. Yetişkin kapısı: çocuğun rastgele geçmesini zorlaştıran kısa bir işlem. Kimlik doğrulaması değildir.
2. Giriş ve e-posta doğrulaması.
3. Aydınlatma metni gösterilir.
4. Açık rıza ayrı ekranda, ayrı kutuyla istenir. Kutu işaretsiz gelir; aydınlatmayla birleştirilmez.
5. Veli, çocuğun velisi veya yasal temsilcisi olduğunu beyan eder.
6. Metin sürümü, amaç, tarih ve hesap onay kaydına yazılır.

Onay metni değişirse yeni onay istenir; verilene kadar senkronizasyon durur.

## 4. Onayın geri çekilmesi ve silme

| İşlem | Hemen | Sonra |
|---|---|---|
| Onayı geri çekme | Senkronizasyon durur, çocuğun sunucudaki kayıtları silinir | Cihazdaki veri kalır; veli ayrıca silebilir |
| Profil silme | Profil ve kayıtları silinir | Yedeklerden en geç 30 günde düşer |
| Hesap silme | Oturumlar kapanır, bütün erişim kesilir | Canlı veriden hemen, yedeklerden en geç 30 günde düşer |

- Apple ile açılan hesap silinirken Apple belirteci de iptal edilmelidir. **Henüz yapılmadı**, Apple geliştirici anahtarı gerekir.
- Yedekten geri dönülürse silme listesi yeniden uygulanmalıdır. **Henüz yapılmadı**, canlı yedek düzeniyle kurulacak.
- Silme, yeniden giriş yapılmasını ister; çocuk açık kalan telefondan hesabı silemez.

## 5. Yetki kuralları

- Her profil tek hesaba aittir. Sorgular profil kimliğini **ve** hesap kimliğini birlikte süzer.
- Yetkisiz ve var olmayan profil aynı 403 yanıtını alır.
- Destek personelinin çocuk kayıtlarına erişim ekranı V1'de yoktur.
- Canlı veritabanına erişim kişiye özel hesapla yapılır ve kaydedilir.
- Çocuk verisi hata mesajına, log'a veya hata izleme aracına yazılmaz.

## 6. Güvenlik

TLS; diskte şifreleme; telefonda oturum belirteçleri için Keychain/Keystore; her yenilemede değişen yenileme belirteci; kod denemesi sınırı; gizli anahtarların depo dışında tutulması (**bu depo herkese açıktır**).

## 7. Tehditler

| Tehdit | Önlem | Doğrulama |
|---|---|---|
| Başka çocuğun verisini kimlik deneyerek görmek | Hesap + profil süzgeci | Her uç için iki hesaplı test |
| Çalınan yenileme belirteci | Döndürme; eski belirteç gelince oturum ailesi kapanır | Tekrar kullanım testi |
| E-posta kodunu denemek | 5 deneme, 10 dakika, IP ve e-posta sınırı | Sınır testi |
| E-postanın kayıtlı olduğunu öğrenmek | Giriş ve sıfırlamada aynı yanıt. Kayıt ucu 409 ile belli eder; istek sınırıyla yavaşlatılır | Yanıt karşılaştırma ve sınır testi |
| Google/Apple hesabıyla hesap ele geçirme | E-posta eşleşmesiyle otomatik bağlama yok | 409 testi |
| Sahte sonuç göndermek | Sınır denetimi; skor sunucuda hesaplanır | Geçersiz kayıt testi |
| Çocuğun hesabı silmesi | Yeniden giriş şartı | `REAUTH_REQUIRED` testi |

## 8. Canlıya çıkmadan kapanacaklar

- [ ] Aydınlatma metni, açık rıza metni ve gizlilik politikası **[Avukat]**
- [ ] Hukuki sebep: yetişkin hesabı için sözleşme, çocuk verisi için açık rıza **[Avukat]**
- [ ] Veli doğrulama düzeyi **[Avukat]**
- [ ] VERBİS yükümlülüğü ve istisnası; güncel eşikleri doğrulayamadım **[Avukat]**
- [ ] Barındırma, e-posta, Google ve Apple için yurt dışına aktarım. İkincil kaynaklar standart sözleşmenin 5 iş günü içinde Kurul'a bildirileceğini söylüyor **[Avukat]**
- [ ] Veri ihlali planı ve bildirim süresi **[Avukat]**
- [ ] Başvurulara yanıt süresi ve başvuru adresi **[Avukat]**
- [ ] Google ve Apple giriş SDK'larının çocuklara yönelik uygulamada kullanım şartları. Uygun değilse V1 yalnızca e-postayla çıkar

## 9. Mağaza kuralları

| Kural | Etkisi | Durum |
|---|---|---|
| [Google Play: hesap silme](https://support.google.com/googleplay/android-developer/answer/13327111) uygulamadan ve web bağlantısından başlatılabilmeli | V1-08 ve web sayfası | Resmî sayfadan okundu |
| [Google Play Families](https://support.google.com/googleplay/android-developer/answer/9893335): çocuk uygulamasında yalnızca buna uygun SDK'lar | Giriş SDK'ları incelenmeli | Resmî sayfadan okundu |
| [Apple 1.3](https://developer.apple.com/app-store/review/guidelines/): Kids kategorisinde dış bağlantı yetişkin kapısının arkasında; üçüncü taraf analitik ve reklam kısıtlı | Yetişkin kapısı, analitiksiz tasarım | Resmî sayfadan okundu |
| Apple 4.8: Google ile giriş varsa gizliliği koruyan eşdeğer seçenek | Apple ile giriş birlikte gelir | Özetten; başvurudan önce asıl metne bakılmalı |
| Apple 5.1.1(v): uygulama içinden hesap silme; gereksiz yere giriş zorunluluğu yok | V1-01 ve V1-08 | Özetten; başvurudan önce asıl metne bakılmalı |

İkincil kaynaklar: [çocuk verisi](https://kvkkolustur.com.tr/rehber/kvkk-cocuk-verileri/), [yurt dışına aktarım](https://bilalalyar.av.tr/yurt-disina-veri-aktarimi-kvkk-2026/). Resmî KVKK sayfaları bu çalışma sırasında açılamadı.
