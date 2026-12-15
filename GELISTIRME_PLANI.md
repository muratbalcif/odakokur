# Geliştirme Yol Haritası / İş Paketleri
F0 (2 hafta): ürün kararları, içerik lisansı, 9–12 pilot, tasarım prototipi, güvenlik tehdit modeli.
F1 (2–3 hafta): monorepo, CI, PostgreSQL, NestJS, Next.js, Compose, SwiftUI, auth, roller, izin.
F2 (3–4 hafta): content versions, okuyucu, ölçüm, sorular, testler; AC: aynı finalize iki kez tek sonuç.
F3 (3–4 hafta): egzersiz DSL, seed, 10–12 oyun, event tracking; AC: farklı cihazlarda aynı seed aynı görev.
F4 (2–3 hafta): plan engine, analitik, raporlar; AC: farklı metin seviyeleri yanlış kıyaslanmaz.
F5 (3–4 hafta): veli/kurum/öğretmen; AC: tenant dışı learner ID ile erişim 403/404.
F6 (2–3 hafta): abonelik, bildirim, gözlemlenebilirlik, release; AC: webhook tekrarında çift hak yok.
F7 (4–6 hafta): pilot, pedagojik inceleme, ölçüm kalibrasyonu, ürün iyileştirmeleri.

## Definition of Done
OpenAPI güncel, unit/integration/E2E testleri yeşil, accessibility kontrolü, güvenlik testleri, migration ileri/geri stratejisi, audit, monitoring, analitik event sözlüğü, QA onayı.

## Önerilen ilk sprint backlog
S1-01 repo ve workspace setup; S1-02 ortak OpenAPI; S1-03 user/auth/roles; S1-04 learner profile; S1-05 consent state machine; S1-06 design tokens; S1-07 onboarding ekranları; S1-08 CI ve smoke tests.
