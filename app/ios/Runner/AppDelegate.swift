import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let alarmChannel = FlutterMethodChannel(
      name: "dev.ezan.vakitrehberi/alarm",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    alarmChannel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any]
      switch call.method {
      case "scheduleAlarms":
        let json = args?["alarmsJson"] as? String ?? "[]"
        EzanAlarmManager.shared.scheduleFromJson(json) { count in
          result(count)
        }
      case "triggerTestAlarm":
        let delay = args?["delaySeconds"] as? Int ?? 10
        EzanAlarmManager.shared.scheduleQuickTest(delaySeconds: delay) { ts in
          result(ts)
        }
      case "stopAlarm":
        result(true)
      case "getAlarmHealth":
        EzanAlarmManager.shared.getAlarmHealth { health in
          result(health)
        }
      case "requestNotificationPermission":
        EzanAlarmManager.shared.requestAuthorization { granted in
          result(granted)
        }
      case "openExactAlarmSettings", "openBatterySettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(true)
      case "updateWidgetData":
        let json = args?["widgetJson"] as? String ?? ""
        EzanAlarmManager.shared.updateWidgetSnapshot(json)
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
