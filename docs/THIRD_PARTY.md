# Üçüncü taraf araç ve paket envanteri

## Depoda kullanılan geliştirme araçları

| Araç | Sürüm | Lisans | Kullanım | Kaynak |
| --- | --- | --- | --- | --- |
| markdownlint-cli2 | 0.24.0 | MIT | Markdown lint | [Resmi depo](https://github.com/DavidAnson/markdownlint-cli2) |
| markdown-link-check | 3.15.0 | ISC | Yerel ve dış bağlantı kontrolü | [Resmi depo](https://github.com/tcort/markdown-link-check) |
| actions/checkout | v4.3.1, SHA CI'da sabit | MIT | CI checkout | [Resmi depo](https://github.com/actions/checkout) |
| actions/setup-node | v4, SHA CI'da sabit | MIT | CI Node.js kurulumu | [Resmi depo](https://github.com/actions/setup-node) |

## Araştırma araçları (`tools/reviews/`)

| Paket | Sürüm | Lisans | Kullanım |
| --- | --- | --- | --- |
| google-play-scraper | ^10.1.4 | MIT | Kamuya açık Google Play mağaza ve Türkçe yorum çekme (`tools/reviews/scrape.mjs`) |
| app-store-scraper | ^0.18.0 | MIT | Kamuya açık App Store arama/künye çekme |

## Uygulama bağımlılıkları (`app/`)

| Paket | Sürüm | Lisans / Kanıt | Kullanım ve Gizlilik |
| --- | --- | --- | --- |
| adhan_dart | 2.0.2 | MIT, [tam lisans](licenses/adhan_dart-2.0.2.txt) | Çevrimdışı namaz vakti ve kıble açısı hesabı; ağ çağrısı / izleyici yok |
| shared_preferences | 2.5.6 | BSD-3-Clause (`pub.dev/packages/shared_preferences`) | Yerel şehir, alarm, zikir ve kaza ayarları; ağ çağrısı / izleyici yok |
| material_ui | ^1.1.0 | BSD-3-Clause (Flutter SDK şablonu) | Flutter UI bileşenleri |
| cupertino_icons | ^1.0.8 | MIT | iOS standart ikon fontu |
| org.json:json (yalnız test) | 20240303 | JSON License (Public Domain) | Yalnızca JVM birim testleri (`testImplementation`); APK'ye eklenmez |

## Bildirim Kaydedici (`tools/notif-logger/`) ve Alarm Çekirdeği

`CONFIRMED`: Gradle Wrapper 8.13 (`notif-logger`), Gradle 9.5.0 / AGP 9.3.1 (`spikes/android-alarm` ve `app/android/`), JUnit 4.13.2 (`EPL-1.0`). Ağ / reklam / izleme SDK'sı eklenmemiştir.

## Vakit hesaplama denemesi (`spikes/prayer-calc/`)

| Paket | Tam sürüm | Lisans / kanıt | Kaynak | Kullanım ve gizlilik |
| --- | --- | --- | --- | --- |
| adhan | 4.4.6 | MIT, [paketle gelen tam lisans](licenses/adhan-4.4.6.txt) | [npm sürüm kaydı](https://registry.npmjs.org/adhan/4.4.6), [resmi depo](https://github.com/batoulapps/adhan-js) | Yerel astronomik hesap; ağ çağrısı/telemetri yok |
