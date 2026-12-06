# G-004 ve Faz A4 — Alarm Dayanıklılık Testleri (`research/06_RELIABILITY_TESTS.md`)

Bu rapor, kendi geliştirdiğimiz `spikes/android-alarm` (`dev.ezan.alarmspike`) ve `tools/notif-logger` (`dev.ezan.notiflogger`) araçlarıyla ölçülen Android alarm ve bildirim güvenilirliği bulgularını belgeler.

Durum etiketleri: `CONFIRMED` (yerel derleme, birim testi veya emülatör koşusuyla ölçülmüş), `REPORTED` (mağaza yorumları veya belgeler), `HYPOTHESIS` (mimari öngörü), `UNKNOWN` (fiziksel cihaz eksikliği nedeniyle ölçülmemiş).

---

## 1. Kapsam ve Test Ortamı

- **Geliştirilen çekirdek:** [`spikes/android-alarm/`](../spikes/android-alarm/README.md) — `AlarmManager.setAlarmClock`, Direct Boot (`LOCKED_BOOT_COMPLETED` + `createDeviceProtectedStorageContext()`), `BOOT_COMPLETED`, `TIME_SET`, `TIMEZONE_CHANGED`, `ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`, `ForegroundService` (`USAGE_ALARM`) ve marka bazlı pil yönlendirmesi.
- **Test edilen ortam (`CONFIRMED`):**
  - Android Studio Emulator `Medium_Phone_API_37.0` (Android API 37, x86_64)
  - Gradle 9.5.0 / Android Gradle Plugin 9.3.1 / JUnit 4.13.2
- **Ölçülemeyen donanım (`UNKNOWN`):**
  - Fiziksel **Xiaomi / Redmi (MIUI/HyperOS)** ve **Samsung (One UI)** cihazlar USB ile bağlı olmadığı için (`adb devices` fiziksel cihaz göstermedi) 72 saatlik gerçek cihaz kabul testi ve S1–S8 rakip/ürün 2 cihaz × 7 gün saha matrisi bu oturumda **koşulmamıştır**.

---

## 2. Birim Testleri ve Lint Sonuçları (`CONFIRMED`)

Komut (`spikes/android-alarm/` içinde):

```powershell
.\gradlew.bat --no-daemon testDebugUnitTest lintDebug assembleDebug
```

- **Sonuç:** `BUILD SUCCESSFUL in 32s`
- **`AlarmPlannerTest` (5/5 test geçti):**
  1. 5 günlük vakit yuvası planlama ve saati geçmiş vakitlerin ertesi güne devretmesi.
  2. Saat dilimi değişiminde (`Europe/Istanbul` ↔ `Europe/Berlin`) epoch milisaniye kaymasının doğruluğu.
  3. Devre dışı yuvaların atlanması ve tam dakika eşleşmesinde ertesi güne devir.
  4. `HH:mm` zaman ayrıştırıcı sınır doğrulaması (`24:00`, `12:60` reddi).
  5. CSV günlük biçimlendirme, virgül kaçışı ve tetiklenme/ses sapma hesabı.
- **`lintDebug` (`warningsAsErrors = true`):** 0 hata. İlk koşuda yakalanan `BatteryLife` (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` Play Store politika uyarısı) ve `DefaultLocale` (`Locale.ROOT`) bulguları giderildi; `ACTION_APPLICATION_DETAILS_SETTINGS` kullanıldı.

---

## 3. Android Emülatör Duman Testi (`CONFIRMED`)

`emulator-5554` üzerinde gerçek zamanlı kurulum ve alarm tetikleme koşuldu; kanıt: [`alarm_log.csv`](evidence/android-alarm/alarm_log.csv) ve [`emulator.png`](evidence/android-alarm/emulator.png).

| Senaryo | Gözlem | Sapma / Gecikme | Durum |
| --- | --- | --- | --- |
| +10 sn `setAlarmClock` test alarmı | `SCHEDULED_TEST` → `TRIGGERED` → `AUDIO_STARTED` (`playback_ok`) | Tetiklenme `+1.983 ms` (~2,0 sn); ses başlangıcı `+1.576 ms` | `CONFIRMED` (emülatör) |
| `BOOT_COMPLETED` alıcısı | 5 günlük vakit (`Sabah`..`Yatsı`) otomatik `setAlarmClock` ile kuruldu | Anlık | `CONFIRMED` (emülatör) |
| `ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` | `cmd appops` ile izin yeniden verildiğinde 5 alarm otomatik yeniden kuruldu | Anlık | `CONFIRMED` (emülatör) |
| Fiziksel Xiaomi 72 saat / 15 alarm | Fiziksel Xiaomi cihaz bağlı değil | `UNKNOWN` | `UNKNOWN` |
| Fiziksel Samsung 72 saat / 15 alarm | Fiziksel Samsung cihaz bağlı değil | `UNKNOWN` | `UNKNOWN` |
| İlk kilit açılmadan (`LOCKED_BOOT_COMPLETED`) | Direct Boot bayrakları ve Device-Protected Storage eklendi; fiziksel cihazda soğuk yeniden başlatma testi yapılmadı | `UNKNOWN` (kodda hazır, donanımda test edilmedi) | `HYPOTHESIS` / `UNKNOWN` |

---

## 4. Rakip Dayanıklılık ve S1–S8 Matrisi Durumu (`UNKNOWN`)

Master Plan Bölüm 5 A4'te öngörülen S1–S8 gerçek cihaz koşuları (Xiaomi + Samsung üzerinde 7 gün × 5 vakit rakip ölçümü) fiziksel test telefonları bağlı olmadığı için yapılmamıştır (`UNKNOWN`). Rakip bildirim güvenilirliği bulguları [`03_REVIEW_MINING.md`](03_REVIEW_MINING.md) içindeki gerçek kullanıcı şikâyet verileriyle (`N` kategorisi) belgelenmiştir (`REPORTED`).
