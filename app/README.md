# Vakit Rehberi (`app/`)

Reklamsız, izleyicisiz, aboneliksiz ve tamamen çevrimdışı çalışan Diyanet yöntemiyle uyumlu namaz vakti ve ezan alarmı Flutter uygulaması.

## Özellikler

- **Ana ekran tek soru:** Aktif vakit, sonraki vakte saniyelik geri sayım, kerahat uyarısı, 6 günlük vakit kartı ve 56+ dp büyük dokunma alanları.
- **81 il + 5 yurt dışı şehir çevrimdışı motor:** `adhan_dart` (MIT, Diyanet yöntemi: 18°/17°, tek gölge boyu, temkinler) + isteğe bağlı cihaz içi GPS.
- **Android yerel alarm çekirdeği (`dev.ezan.vakit_rehberi`):** `AlarmManager.setAlarmClock`, Direct Boot (`LOCKED_BOOT_COMPLETED` + Device-Protected Storage), `BOOT_COMPLETED`, `TIMEZONE_CHANGED`, `SCHEDULE_EXACT_ALARM` izin geri alma algılama, `ForegroundService` (`USAGE_ALARM`), Xiaomi/Samsung pil yönlendirmesi ve "+10 sn Test Alarmı".
- **iOS yerel alarm köprüsü:** `UNUserNotificationCenter` 12 günlük (60 bildirim) kayan pencere + iOS 26+ algılama.
- **Ana ekran widget'ı:** Android `PrayerWidgetProvider` + iOS `WidgetKit` şablonu (`native/ios/`).
- **İmsakiye & Dini Günler:** 30 gün / 365 gün çevrimdışı tablo, Hicri tarih ve 2026–2027 dini günler.
- **Kıble Pusulası:** Cihaz manyetometresi (`TYPE_ROTATION_VECTOR`) + kalibrasyon uyarısı + derece yedeği.
- **Zikirmatik & Kaza Takibi:** Kalıcı yerel sayaçlar; Hadis/Dua/Kuran alanı `docs/LICENSES.md` onayı olmadan üçüncü taraf metin içermez (`K5`).
- **Basit Mod (60+ Yaş):** Dev punto, tek sütun görünüm ve ayar kilidi; tüm ekranlar `%200` yazı ölçeğinde (`TextScaler.linear(2.0)`) sıfır taşmayla test edilmiştir.

## Komutlar

```bash
cd app
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```
