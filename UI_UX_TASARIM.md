# UI/UX Tasarım Sistemi ve Ekran Spesifikasyonu v1.0
## Görsel yön
İsim geçici: OdakOkur. Eğitim odaklı, sakin, modern. Ana renk #4F46E5 (indigo), ikincil #0D9488 (turkuaz), vurgu #F59E0B; zemin #F8FAFC, metin #0F172A. Çocuk deneyiminde oyunlaştırma artar, yetişkin deneyiminde daha sade tipografi. 8 px spacing grid, kart radius 16–20 px, dokunma hedefi minimum 44×44 px. Yazı tipi sistem fontu; metin ölçeği kullanıcı ayarına uyumlu. Renk tek başına anlam taşımaz.

## Bilgi mimarisi
Öğrenci: Ana Sayfa / Oku / Dikkat Oyunları / Programım / Gelişim / Profil.
Veli: Çocuklarım / Raporlar / İzinler / Abonelik.
Öğretmen: Sınıflar / Görevler / Öğrenci Gelişimi / İçerikler.
Admin: İçerik / Egzersiz Konfigürasyonu / Kurumlar / Audit.

## Ekran listesi ve durumlar
UX-01 Karşılama: ürün vaadi, kayıt/giriş, erişilebilirlik.
UX-02 Rol ve profil: yetişkin/çocuk/öğretmen; çocuk için veli onayı akışı.
UX-03 Başlangıç testi: süre, içerik zorluğu, anlama; hazırlık/çalışıyor/bitirildi/hata.
UX-04 Öğrenci dashboard: günlük görev, okuma ve dikkat kartları, haftalık ilerleme.
UX-05 Okuma kütüphanesi: filtre, yaş bandı, metin uzunluğu, kategori, boş sonuç.
UX-06 Okuyucu: metin, font, aralık, tema, hız, duraklat, bitir; kaydedilmemiş oturum uyarısı.
UX-07 Anlama testi: tek soru, ilerleme, geri dönüş kuralları, teslim onayı.
UX-08 Egzersiz kataloğu: kategoriler, zorluk, süre, ücretsiz/premium.
UX-09 Dikkat oyunu: hedef, ilerleme, hata, erişilebilir süre seçeneği, sonuç.
UX-10 Sonuç: WPM, anlama ayrı; koşullar ve önerilen sonraki çalışma.
UX-11 Gelişim: dönem seçimi, ayrı metrik grafikleri, karşılaştırılabilirlik açıklaması.
UX-12 Programım: günlük görev, tamamlananlar, erteleme.
UX-13 Veli paneli: çocuk seçimi, rapor, izin, ekran süresi ve bildirim tercihleri.
UX-14 Öğretmen paneli: sınıf listesi, atama, toplu ilerleme; öğrenci erişimi sınırlı.
UX-15 Abonelik: plan, haklar, fiyat, mağaza uygun ödeme, iptal yönetimi.
UX-16 Ayarlar: erişilebilirlik, gizlilik, veri talebi, bildirim, çıkış.

## Responsive
Web: >=1200 sidebar 240 px + 12 kolon; tablet 768–1199 dar sidebar; mobil <768 alt navigasyon 4 ana hedef ve profil menüsü. Mobil native ekranlar aynı bilgi mimarisini kullanır ancak sistem navigasyonuna uyar. Okuyucu distraction-free tam ekran olabilir.

## Etkileşim kuralları
Her ekran loading/empty/error/offline/permission-denied durumları içerir. Kritik aksiyonlarda undo veya doğrulama. Sonuçlar cihazdan sunucuya kesinleşmeden 'kaydedildi' gösterilmez. Çocuklarda reklam/karanlık desen kullanılmaz. Okuma ekranında metin genişliği masaüstünde 65–75 karakter civarında; satır yüksekliği 1.5–1.8. Oyunlarda zaman baskısı opsiyonel; renk körlüğü için şekil ve metin ipuçları.

## Öncelikli kullanıcı yolculukları
Yetişkin: Kayıt → hedef seçimi → başlangıç testi → günlük plan → okuma → anlama → rapor.
Veli/çocuk: Veli kayıt → çocuk profili → izin → çocuk başlangıç testi → günlük görev → veli raporu.
Öğretmen: Kurum daveti → sınıf → öğrenciler → içerik atama → toplu rapor.
