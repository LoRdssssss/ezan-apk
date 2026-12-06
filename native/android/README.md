# Android Yerel Modülleri (`native/android/`)

Üretim Android alarm, Direct Boot, ön plan ses servisi, OEM pil yönlendirmesi ve ana ekran widget kodları doğrudan Flutter Android projesi içinde derlenir:

- [`app/android/.../AlarmModels.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/AlarmModels.kt)
- [`app/android/.../AlarmStorage.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/AlarmStorage.kt)
- [`app/android/.../AlarmScheduler.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/AlarmScheduler.kt)
- [`app/android/.../AlarmReceiver.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/AlarmReceiver.kt)
- [`app/android/.../AlarmForegroundService.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/AlarmForegroundService.kt)
- [`app/android/.../OemBatteryHelper.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/OemBatteryHelper.kt)
- [`app/android/.../PrayerWidgetProvider.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/PrayerWidgetProvider.kt)
- [`app/android/.../MainActivity.kt`](../../app/android/app/src/main/kotlin/dev/ezan/vakit_rehberi/MainActivity.kt)

Ayrıca bağımsız deney ve emülatör duman testi için [`spikes/android-alarm/`](../../spikes/android-alarm/README.md) mevcuttur.
