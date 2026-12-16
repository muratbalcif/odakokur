# API

Sözleşme koddan üretilir: `backend/openapi.json` (`npm run openapi`). Geliştirmede etkileşimli belge: `http://localhost:3000/docs`.

Taban adres `/api/v1`. Sağlık ucu `/health`.

## Yanıt

```json
{ "success": true, "data": {}, "meta": null }
{ "success": false, "error": { "code": "FORBIDDEN", "message": "Bu kayda erişim yok.", "requestId": "…" } }
```

Büyüyebilen listelerde `meta` `{ page, limit, total }` taşır; `limit` en çok 100'dür. Uygulama `code` alanına göre davranır. 204 yanıtının gövdesi yoktur.

| Durum | Kodlar |
|---|---|
| 400 | `INVALID_REQUEST` (`details` listesiyle), `INVALID_CODE` |
| 401 | `UNAUTHENTICATED`, `INVALID_CREDENTIALS` |
| 403 | `FORBIDDEN`, `CONSENT_REQUIRED`, `EMAIL_NOT_VERIFIED`, `REAUTH_REQUIRED` |
| 404 | `NOT_FOUND` |
| 409 | `EMAIL_TAKEN`, `ACCOUNT_EXISTS`, `SELF_PROFILE_EXISTS`, `CONSENT_VERSION_OUTDATED`, `IDEMPOTENCY_CONFLICT` |
| 429 | `RATE_LIMITED` (`Retry-After` başlığıyla) |
| 500, 503 | `INTERNAL`, `PROVIDER_NOT_CONFIGURED` |

Olmayan profil ile başkasına ait profil aynı 403 yanıtını alır; kimliğin var olduğu anlaşılmaz.

## Kimlik

- Kayıt oturum açmaz; e-postadaki altı haneli kodla `verify-email` oturum açar.
- Erişim belirteci 15 dakika, yenileme belirteci 60 gün geçerlidir ve her yenilemede değişir.
- Eski belirteç 30 saniye içinde yeniden denenebilir; daha sonra gelirse oturum kapanır. **Uygulama aynı anda tek yenileme yapmalıdır.**
- Hesap silme, veri indirme, profil silme ve onay değiştirme son 10 dakikada gerçek giriş ister.
- Google veya Apple e-postası başka bir hesapta varsa kendiliğinden bağlanmaz (`ACCOUNT_EXISTS`).

## Oturum kaydı

`POST /reading/sessions` ve `POST /exercises/sessions`, cihazda bir kez üretilen UUID ile `Idempotency-Key` başlığı ister. Aynı anahtar aynı kayıtla gelirse ilk sonuç döner, farklı kayıtla gelirse 409.

- Okumada doğru sayısı veya hız değil, seçilen şıklar (`answers`) ve `activeMs` gönderilir. Puanı sunucu hesaplar.
- Hata sayısı ve süre cihazın beyanıdır; sunucu yalnızca sınırlarını denetler.

## Sürümleme

`/v1` içinde yalnızca ekleme yapılır. Alan silmek, anlam değiştirmek veya zorunlu alan eklemek `/v2` ister.
