# G-004 — Android Alarm Çekirdeği Denemesi (`spikes/android-alarm`)

`AlarmManager.setAlarmClock`, Direct Boot (`LOCKED_BOOT_COMPLETED`), saat/saat dilimi değişim alıcıları (`TIME_SET`, `TIMEZONE_CHANGED`), kesin alarm izni geri alma algılaması (`ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`), `ForegroundService` ile ses çalma ve marka bazlı pil yönlendirmesini doğrulayan yalın Kotlin uygulaması.

## Özellikler

- **5 günlük vakit yuvası + hızlı +10 sn test alarmı:** `AlarmManager.setAlarmClock` ile planlama.
- **Direct Boot desteği:** `android:directBootAware="true"` ve `createDeviceProtectedStorageContext()` ile yeniden başlatma sonrası kilit açılmadan (`LOCKED_BOOT_COMPLETED`) yeniden planlama.
- **İzin geri alma yakalama:** `canScheduleExactAlarms()` kontrolü ve izin geri alınınca uyarı + CSV kaydı.
- **Ön plan servisi ve özgün ses:** `ezan_chime.wav` (Python ile sentezlenmiş özgün ses, CC0) `AudioAttributes.USAGE_ALARM` ile çalınır; bildirimde "Durdur" düğmesi bulunur.
- **Kendi alarm günlüğü:** `alarm_log.csv` (`event_type, slot_id, label, scheduled_ms, ..., drift_ms, audio_delay_ms`).
- **Marka bazlı pil yönlendirmesi:** Xiaomi MIUI/HyperOS Autostart ve Samsung One UI pil ekranı niyetleri.

## Derleme ve test

```bash
cd spikes/android-alarm
./gradlew --no-daemon testDebugUnitTest lintDebug assembleDebug
```

## Doğrulama durumu

- **Birim testleri & Lint (`AlarmPlannerTest`):** Çalıştırıldı ve geçti (bkz. `research/06_RELIABILITY_TESTS.md`).
- **Emülatör duman testi (`Medium_Phone_API_37.0`):** Bu makinede Android emülatörü üzerinde test edildi.
- **Fiziksel Xiaomi / Samsung 72 saat testi:** `UNKNOWN` — geliştirme ortamında fiziksel USB cihaz bağlı olmadığı için gerçek donanım 72 saat testi henüz yapılamadı.
