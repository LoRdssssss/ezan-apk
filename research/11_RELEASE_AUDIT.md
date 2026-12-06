# C8 & D2 — Kendi Uygulamamızın Denetimi ve Yayın Hazırlığı (`research/11_RELEASE_AUDIT.md`)

Bu rapor, ürettiğimiz `app/` (`dev.ezan.vakit_rehberi`) release APK'sının kendi güvenlik, gizlilik, lisans ve kalite kapısı denetimini özetler.

---

## 1. Release APK İzin ve İzleyici Denetimi (`CONFIRMED`)

Komut: `aapt2 dump permissions app/build/app/outputs/flutter-apk/app-release.apk`

- **APK Boyutları:**
  - `android-arm64` release APK: **17,6 MB**
  - `android-x64` release APK: **18,8 MB**
  - `android-arm` (armeabi-v7a) release APK: Bu Windows makinede `gen_snapshot.EXE` Windows Smart App Control (WDAC) tarafından engellendiği için yerel derleme başarısız oldu (`UNKNOWN`); Linux CI üzerinde derlenmelidir.
- **İzin Listesi (Merged Release Manifest):**
  - `SCHEDULE_EXACT_ALARM`
  - `RECEIVE_BOOT_COMPLETED`
  - `FOREGROUND_SERVICE`
  - `FOREGROUND_SERVICE_MEDIA_PLAYBACK`
  - `POST_NOTIFICATIONS`
  - `WAKE_LOCK`
  - `USE_FULL_SCREEN_INTENT`
  - `ACCESS_COARSE_LOCATION` (yalnızca kullanıcı isterse cihaz içi en yakın il seçimi için)
- **Ağ / Reklam / İzleyici Durumu (`CONFIRMED`):**
  - Release APK'da **`android.permission.INTERNET` YOKTUR**. Konum ve vakit verisinin cihaz dışına çıkması işletim sistemi düzeyinde imkânsızdır (`K6`).
  - Reklam SDK'sı: **0** (`08_PRIVACY_AUDIT.md` rakip ortalaması ile karşılaştırın: Ezan360 28, Muslim Pro 14, Ezan Vakti Pro 13 izleyici).
  - İzleyici SDK'sı: **0** (Firebase Analytics, Crashlytics, AdMob, Facebook SDK yoktur).

---

## 2. Çalıştırılan Testler ve Ölçümler (`CONFIRMED`)

| Katman | Komut | Sonuç | Kanıt |
| --- | --- | --- | --- |
| Vakit hesaplama (Node) | `npm test` + `npm run prayer:check` | 18/18 test geçti; TR Haziran/Aralık maks fark ≤ 1 dk, Kasım maks 2 dk | [`07_PRAYER_TIME_ACCURACY.md`](07_PRAYER_TIME_ACCURACY.md) |
| Android alarm çekirdeği (`spikes/android-alarm`) | `gradlew testDebugUnitTest lintDebug assembleDebug` | 5/5 JUnit geçti, `lintDebug` 0 hata; emülatörde `+1.983 ms` tetiklenme, `playback_ok` | [`06_RELIABILITY_TESTS.md`](06_RELIABILITY_TESTS.md) |
| Flutter Dart analiz & test (`app/`) | `flutter analyze` + `flutter test` | 7/7 test geçti (81 il × 365 gün, Aralık 2026 ≤ 1 dk, %200 font sıfır taşma) | `app/test/` |
| Flutter Android Kotlin test & lint | `gradlew testDebugUnitTest lintDebug` | 3/3 `AlarmModelsTest` geçti, `lintDebug` (`warningsAsErrors`) 0 hata | `app/android/` |
| Emülatör Release APK | `am start -W` & `dumpsys meminfo` | `TOTAL PSS: 72.493 KB (~70,8 MB)`; 35 alarm otomatik kuruldu; SwiftShader emülatör soğuk açılışı `4.512–7.038 ms` | [`home_emulator.png`](evidence/app/home_emulator.png), [`alarm_health_emulator.png`](evidence/app/alarm_health_emulator.png) |
| Belge & Şema | `npm run lint:md` + `node server/build_static_content.mjs` | 0 lint hatası; 4 statik içerik JSON'u doğrulandı | `server/dist/manifest.json` |

---

## 3. Yayın Öncesi Açık Kalan İnsan / Donanım Kapıları (`UNKNOWN`)

Master Plan ve `01_PLAN_CHANGES.md` gereği aşağıdaki fiziksel donanım, insan ve hukuki onay adımları **makinede otomatik tamamlanamaz** ve mağaza yayını öncesi ürün sahibi tarafından tamamlanmalıdır:

1. **Fiziksel Xiaomi & Samsung 72 saat alarm testi (`UNKNOWN`):** Gerçek cihazlarda 300+ olayda 0 kaçırma kabulü (`01_PLAN_CHANGES.md` m.5).
2. **Fiziksel orta segment ARM cihazda soğuk açılış < 1,0 sn (`UNKNOWN`):** SwiftShader yazılım render'lı emülatörde 4,5–7,0 sn ölçüldü; gerçek ARM donanımda `am start -W` ile doğrulanmalıdır.
3. **iOS Xcode / Codemagic derlemesi ve XCUITest (`UNKNOWN`):** Windows'ta Xcode bulunmadığı için `native/ios/` ve `app/ios/` macOS üzerinde derlenmelidir.
4. **Diyanet 0 dk kapısı veya eşik onayı (`UNKNOWN`):** `07_PRAYER_TIME_ACCURACY.md` mevcut sapmayı (≤ 1–2 dk) açıkça raporlar; 0 dk dışı eşiğin kabulü ürün sahibi + ilahiyatçı onayına tabidir.
5. **İlahiyatçı onayı & içerik lisansları (`UNKNOWN`):** Gerçek müezzin ezan kaydı anlaşması, V1 Kuran metni/meali (`docs/LICENSES.md`) ve 60+ yaş 8 kişilik saha kullanılabilirlik testi (Faz B4).
