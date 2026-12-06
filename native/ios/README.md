# iOS Yerel Modülleri (`native/ios/`)

G-005 hibrit iOS alarm stratejisi ve WidgetKit uzantısı:

- Alarm yöneticisi (`UNUserNotificationCenter` 64 bildirim / 12 gün kayan pencere + iOS 26+ sürüm tanıma): [`app/ios/Runner/EzanAlarmManager.swift`](../../app/ios/Runner/EzanAlarmManager.swift)
- Flutter köprüsü: [`app/ios/Runner/AppDelegate.swift`](../../app/ios/Runner/AppDelegate.swift)
- WidgetKit uzantı şablonu (Xcode'da Widget Extension target eklenerek bağlanır): [`PrayerWidgetExtension.swift`](PrayerWidgetExtension.swift)

**Derleme durumu (`UNKNOWN`):** Windows ortamında Xcode bulunmadığı için iOS derlemesi ve XCUITest macOS / Codemagic ortamında doğrulanmalıdır.
