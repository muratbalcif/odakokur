# Mobil–backend entegrasyon sözleşmesi (Faz 2)

Uçlar: `backend/openapi.json`. Ortak kurallar: [API](../API.md).

## Akış

1. Kayıt önce cihaza, kendi UUID'siyle yazılır. Ağ hatası çalışmayı veya sonuç ekranını bekletmez.
2. Uygulama açılınca, ön plana dönünce ve kayıttan sonra bekleyenler tek tek gönderilir; UUID `Idempotency-Key` olur.
3. 201 alınca kayıt "gönderildi" sayılır. 400, 404 veya `IDEMPOTENCY_CONFLICT` alan kayıt cihazda kalır, yeniden gönderilmez.
4. Yeni cihazda geçmiş, oturum listeleri sayfalanarak iner ve `completedAt`, eşitse `id` sırasıyla dizilir. Çok cihaz sık kullanılırsa imleçli toplu uç eklenebilir.

| Yanıt | Uygulama |
|---|---|
| Bağlantı yok, 5xx, 429 | Bekler, artan aralıklarla yeniden dener |
| 401 | Bir kez yeniler; olmazsa giriş ister, yerel veri durur |
| `CONSENT_REQUIRED` | Göndermeyi durdurur, bütün yerel kayıtları "gönderilmedi" sayar, veliye bildirir |
| `FORBIDDEN` | Profil silinmiş olabilir; "cihazda tut" veya "sil" sorar |

## Mevcut uygulamada gereken değişiklikler

| Bugün | Gereken |
|---|---|
| Kayıtların kimliği yok | Her kayda UUID; eskilere dönüşümde bir kez verilir |
| Yalnızca bitiş saati var, saat dilimi yok | UTC `startedAt` ve `completedAt`; eski kayıtta başlangıç = bitiş − süre |
| Okumada yalnızca doğru sayısı var | Seçilen şıklar da saklanmalı |
| Eski okumalarda şıklar bilinmiyor | **Açık karar:** eski okumalar yalnızca cihazda kalır veya bir kerelik aktarım ucu yazılır |
| Tek kullanıcı | Profil listesi; mevcut veri ilk profile taşınır |

`state-v2` yazılıp geri okunmadan `state-v1` silinmez.

## Eşleme

| Uygulama | API |
|---|---|
| `tohum-v1` | `slug: tohum`, `version: 1` |
| `ageBand` 0, 1, 2, 3 | `AGE_6_8`, `AGE_9_12`, `AGE_13_17`, `AGE_18_PLUS` |
| `sayi`, `harf`, `renk`, `farkli`, `hafiza` | `NUMBER_TABLE`, `LETTER_FIND`, `COLOR_TRAP`, `ODD_ONE_OUT`, `LIGHT_SEQUENCE` |
| `…/kelime`, `…/sira`, `…/harf` | `WORD_HUNT`, `ORDERING`, `LETTER_FIND` + `contentId` |
| `calisma/tempo`, `calisma/grup` | `PACED_READING`, `WORD_GROUPS` + son okunan metnin `contentId`'si |
