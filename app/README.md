# OdakOkur

Flutter ile Android ve iOS uygulaması. Veriler cihazda tutulur; `backend/` henüz bağlı değildir (Faz 2).

```bash
flutter run
flutter test
flutter analyze
dart run tool/make_sounds.dart       # oyun seslerini yeniden üretir
flutter test tool/make_icons.dart   # simgeleri ve açılış görsellerini yeniden üretir
```

- `lib/texts.dart`: metinler ve sorular (taslak, uzman incelemesi gerekir)
- `lib/more_texts.dart`: haritada olmayan günlük antrenman metinleri (taslak)
- `lib/store.dart`: kayıt, hız ve anlama hesabı
- `lib/reading.dart`: okuma, sorular, sonuç
- `lib/training.dart`: hız çalışmaları (tempolu okuma, kelime grupları)
- `lib/world.dart`: öğrenme dünyası, bölgeler ve duraklar
- `lib/scenes.dart`: bölge çizimleri
- `lib/friends.dart`: yol arkadaşı karakterleri
- `lib/palette.dart`: marka renkleri
- `lib/motion.dart`: animasyon yardımcıları
- `lib/focus_games.dart`: renk tuzağı, farklı olanı bul, ışık sırası
- `lib/games_tab.dart`: Oyunlar sekmesi, oyun adları ve renkleri
- `lib/sounds.dart`: ses efektleri
- `lib/activity.dart`: oyunların ortak çerçevesi
- `lib/game.dart`: harf bulma, sayı tablosu, kelime ve sıralama oyunları
