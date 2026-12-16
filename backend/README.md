# OdakOkur backend

Gerekenler: Node 22, Docker.

```bash
cp .env.example .env        # JWT_SECRET değerini doldurun: openssl rand -hex 32
npm ci
npm run db:up               # PostgreSQL 5433, Redis 6380
npx prisma generate
npm run db:migrate
npm run db:seed             # 42 metin, 9 egzersiz
npm run dev                 # http://localhost:3000/docs
```

```bash
npm test                    # hesaplar
npm run test:e2e            # ayrı test veritabanını sıfırdan kurar
npm run test:backup         # yedekle, geri yükle, karşılaştır
npm run openapi             # openapi.json dosyasını yeniler
docker compose --profile api up --build
```

SMTP ayarlanmadıysa doğrulama kodları geliştirmede konsola yazılır; canlıda SMTP zorunludur.

Metinler `app/lib/texts.dart` dosyasından gelir: `cd app && dart run tool/export_content.dart`, ardından `npm run db:seed`.
