import Foundation
import UserNotifications

#if canImport(BackgroundTasks)
import BackgroundTasks
#endif

struct ScheduledAlarmSpec: Codable {
    let id: Int
    let prayerKey: String
    let label: String
    let triggerAtMillis: Int64
    let soundType: String
    let isPreReminder: Bool
}

/// G-005 Hybrid iOS Alarm Manager:
/// - Uses UNUserNotificationCenter 12-day sliding window (max 60 of 64 pending slots) on iOS 18 and earlier,
///   and serves as fallback on iOS 26+ until AlarmKit entitlement/target SDK is linked in Xcode.
final class EzanAlarmManager {
    static let shared = EzanAlarmManager()
    static let maxSlidingWindowRequests = 60
    static let appGroupSuite = "group.dev.ezan.vakitrehberi"

    private let center = UNUserNotificationCenter.current()

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    func scheduleFromJson(_ json: String, completion: @escaping (Int) -> Void) {
        guard let data = json.data(using: .utf8),
              let specs = try? JSONDecoder().decode([ScheduledAlarmSpec].self, from: data) else {
            completion(0)
            return
        }

        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
        let upcoming = specs
            .filter { $0.triggerAtMillis > nowMs }
            .sorted { $0.triggerAtMillis < $1.triggerAtMillis }
            .prefix(Self.maxSlidingWindowRequests)

        center.removeAllPendingNotificationRequests()
        var armed = 0
        for spec in upcoming {
            let content = UNMutableNotificationContent()
            content.title = spec.isPreReminder ? "Vakit Yaklaşıyor: \(spec.label)" : "Namaz Vakti: \(spec.label)"
            content.body = "Vakit geldi."
            if spec.soundType != "silent" {
                content.sound = UNNotificationSound.default
            }
            if #available(iOS 15.0, *) {
                content.interruptionLevel = .timeSensitive
            }

            let fireDate = Date(timeIntervalSince1970: TimeInterval(spec.triggerAtMillis) / 1000.0)
            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let req = UNNotificationRequest(identifier: "vakit_\(spec.id)", content: content, trigger: trigger)
            center.add(req)
            armed += 1
        }
        completion(armed)
    }

    func scheduleQuickTest(delaySeconds: Int, completion: @escaping (Int64) -> Void) {
        let content = UNMutableNotificationContent()
        content.title = "Test Alarmı"
        content.body = "Vakit Rehberi sesli uyarı testi."
        content.sound = UNNotificationSound.default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(5, delaySeconds)), repeats: false)
        let req = UNNotificationRequest(identifier: "vakit_test_9999", content: content, trigger: trigger)
        center.add(req)
        let targetMs = Int64((Date().timeIntervalSince1970 + Double(delaySeconds)) * 1000)
        completion(targetMs)
    }

    func updateWidgetSnapshot(_ widgetJson: String) {
        if let defaults = UserDefaults(suiteName: Self.appGroupSuite) {
            defaults.set(widgetJson, forKey: "widget_snapshot_json")
        }
    }

    func getAlarmHealth(completion: @escaping ([String: Any]) -> Void) {
        center.getNotificationSettings { settings in
            self.center.getPendingNotificationRequests { pending in
                let engineLabel: String
                if #available(iOS 26.0, *) {
                    engineLabel = "iOS 26+ (AlarmKit / UNUserNotificationCenter hibrit)"
                } else {
                    engineLabel = "UNUserNotificationCenter (12 gün / 64 bildirim kayan pencere)"
                }
                let authorized = settings.authorizationStatus == .authorized
                let approxDays = max(0, pending.count / 5)
                DispatchQueue.main.async {
                    completion([
                        "status": authorized ? "OK" : "NOTIFICATION_DENIED",
                        "canScheduleExactAlarms": authorized,
                        "notificationsEnabled": authorized,
                        "batteryIgnored": true,
                        "oemBrand": "APPLE_IOS",
                        "oemGuidance": "\(engineLabel) — Kalan güvenli alarm penceresi: ~\(approxDays) gün (\(pending.count)/64 bildirim).",
                        "armedCount": pending.count,
                        "warning": authorized ? NSNull() : "Bildirim izni kapalı; Ayarlar'dan izin verin.",
                        "recentLogs": [],
                    ])
                }
            }
        }
    }
}
