import 'dart:convert';
import 'package:flutter/services.dart';

class AlarmHealthStatus {
  const AlarmHealthStatus({
    required this.status,
    required this.canScheduleExactAlarms,
    required this.notificationsEnabled,
    required this.batteryIgnored,
    required this.oemBrand,
    required this.oemGuidance,
    required this.armedCount,
    required this.warning,
    required this.recentLogs,
  });

  final String status;
  final bool canScheduleExactAlarms;
  final bool notificationsEnabled;
  final bool batteryIgnored;
  final String oemBrand;
  final String oemGuidance;
  final int armedCount;
  final String? warning;
  final List<String> recentLogs;

  factory AlarmHealthStatus.fallback() => const AlarmHealthStatus(
        status: 'OK',
        canScheduleExactAlarms: true,
        notificationsEnabled: true,
        batteryIgnored: true,
        oemBrand: 'TEST',
        oemGuidance: 'Yerel platform servisi bağlı değil (test/masaüstü modu).',
        armedCount: 0,
        warning: null,
        recentLogs: [],
      );
}

class CompassSample {
  const CompassSample({required this.available, required this.azimuth, required this.accuracy});
  final bool available;
  final double azimuth;
  final int accuracy;
}

class NativeBridge {
  static const MethodChannel _alarmChannel = MethodChannel('dev.ezan.vakitrehberi/alarm');
  static const MethodChannel _locationChannel = MethodChannel('dev.ezan.vakitrehberi/location');
  static const EventChannel _compassChannel = EventChannel('dev.ezan.vakitrehberi/compass');

  Future<int> scheduleAlarms(List<Map<String, dynamic>> alarms) async {
    try {
      final res = await _alarmChannel.invokeMethod<int>('scheduleAlarms', {
        'alarmsJson': jsonEncode(alarms),
      });
      return res ?? 0;
    } on MissingPluginException {
      return 0;
    } on PlatformException {
      return 0;
    }
  }

  Future<int> triggerTestAlarm({int delaySeconds = 10}) async {
    try {
      final res = await _alarmChannel.invokeMethod<num>('triggerTestAlarm', {
        'delaySeconds': delaySeconds,
      });
      return res?.toInt() ?? -1;
    } on MissingPluginException {
      return -1;
    } on PlatformException {
      return -1;
    }
  }

  Future<void> stopAlarm() async {
    try {
      await _alarmChannel.invokeMethod('stopAlarm');
    } on MissingPluginException {
      // No-op in tests.
    } on PlatformException {
      // No-op.
    }
  }

  Future<AlarmHealthStatus> getAlarmHealth() async {
    try {
      final map = await _alarmChannel.invokeMapMethod<String, dynamic>('getAlarmHealth');
      if (map == null) return AlarmHealthStatus.fallback();
      return AlarmHealthStatus(
        status: map['status'] as String? ?? 'UNKNOWN',
        canScheduleExactAlarms: map['canScheduleExactAlarms'] as bool? ?? false,
        notificationsEnabled: map['notificationsEnabled'] as bool? ?? false,
        batteryIgnored: map['batteryIgnored'] as bool? ?? false,
        oemBrand: map['oemBrand'] as String? ?? 'OTHER',
        oemGuidance: map['oemGuidance'] as String? ?? '',
        armedCount: (map['armedCount'] as num?)?.toInt() ?? 0,
        warning: map['warning'] as String?,
        recentLogs: (map['recentLogs'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      );
    } on MissingPluginException {
      return AlarmHealthStatus.fallback();
    } on PlatformException {
      return AlarmHealthStatus.fallback();
    }
  }

  Future<void> requestNotificationPermission() async {
    try {
      await _alarmChannel.invokeMethod('requestNotificationPermission');
    } on MissingPluginException {
      // No-op.
    }
  }

  Future<void> openExactAlarmSettings() async {
    try {
      await _alarmChannel.invokeMethod('openExactAlarmSettings');
    } on MissingPluginException {
      // No-op.
    }
  }

  Future<void> openBatterySettings() async {
    try {
      await _alarmChannel.invokeMethod('openBatterySettings');
    } on MissingPluginException {
      // No-op.
    }
  }

  Future<void> updateWidgetData(Map<String, dynamic> snapshot) async {
    try {
      await _alarmChannel.invokeMethod('updateWidgetData', {
        'widgetJson': jsonEncode(snapshot),
      });
    } on MissingPluginException {
      // No-op.
    }
  }

  Future<({double lat, double lon})?> getLastKnownLocation() async {
    try {
      final map = await _locationChannel.invokeMapMethod<String, dynamic>('getLastKnownLocation');
      if (map == null) return null;
      return (
        lat: (map['latitude'] as num).toDouble(),
        lon: (map['longitude'] as num).toDouble(),
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Stream<CompassSample> compassStream() {
    return _compassChannel.receiveBroadcastStream().map((raw) {
      if (raw is Map) {
        return CompassSample(
          available: raw['available'] as bool? ?? false,
          azimuth: (raw['azimuth'] as num?)?.toDouble() ?? 0.0,
          accuracy: (raw['accuracy'] as num?)?.toInt() ?? 0,
        );
      }
      return const CompassSample(available: false, azimuth: 0, accuracy: 0);
    }).handleError((_) {});
  }
}
