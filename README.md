# ezan-apk (Vakit Rehberi)

Reklamsız, izleyicisiz, aboneliksiz, Diyanet yöntemiyle uyumlu ve internetsiz namaz vakti + ezan alarmı uygulaması (Android + iOS).

## Belgeler ve Mimari

- Ana plan & değişiklikler: [`research/00_MASTER_PLAN.md`](research/00_MASTER_PLAN.md) · [`research/01_PLAN_CHANGES.md`](research/01_PLAN_CHANGES.md)
- Ajan kuralları: [`AGENTS.md`](AGENTS.md)
- Faz A araştırmaları (`A1`–`A7`): [`research/README.md`](research/README.md) (20 rakip, 23.991 yorum, Exodus gizlilik denetimi, 3 mevsim × 25 şehir Diyanet karşılaştırması, PRD)
- Tasarım sistemi & marka: [`design/DESIGN_SYSTEM.md`](design/DESIGN_SYSTEM.md) · [`design/BRAND.md`](design/BRAND.md)
- Yayın denetimi: [`research/11_RELEASE_AUDIT.md`](research/11_RELEASE_AUDIT.md)
- İçerik izinleri & üçüncü taraf envanteri: [`docs/LICENSES.md`](docs/LICENSES.md) · [`docs/THIRD_PARTY.md`](docs/THIRD_PARTY.md)

## Klasörler

| Yol | Amaç |
| --- | --- |
| [`app/`](app/README.md) | Flutter mobil uygulaması (`adhan_dart`, %200 font uyumu, Basit Mod, Kıble, Zikirmatik, İmsakiye) |
| [`native/android/`](native/android/README.md) | Android Kotlin `AlarmManager.setAlarmClock`, Direct Boot, ForegroundService, Widget dokümantasyonu |
| [`native/ios/`](native/ios/README.md) | iOS Swift hibrit alarm yöneticisi ve WidgetKit şablonu |
| [`spikes/android-alarm/`](spikes/android-alarm/README.md) | G-004 bağımsız Android alarm çekirdeği prototipi |
| [`spikes/prayer-calc/`](spikes/prayer-calc/README.md) | G-007 çevrimdışı vakit hesaplama ve Diyanet karşılaştırma motoru |
| [`content/`](content/README.md) | Lisans durumu belgeli 81 il, zikir, dini günler ve özgün sentezlenmiş uyarı sesleri |
| [`server/`](server/README.md) | Statik içerik şema doğrulayıcısı ve SHA-256 manifest üreticisi |
| [`tools/notif-logger/`](tools/notif-logger/README.md) | Bildirim Kaydedici test aracı |

## Hızlı Doğrulama

```bash
npm ci
npm test
npm run prayer:check
npm run lint:md
node server/build_static_content.mjs
cd app && flutter analyze && flutter test
```
