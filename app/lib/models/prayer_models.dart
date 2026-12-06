class CityLocation {
  const CityLocation({
    required this.id,
    required this.plate,
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
    required this.tz,
  });

  final String id;
  final int plate;
  final String name;
  final String country;
  final double lat;
  final double lon;
  final String tz;

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    return CityLocation(
      id: json['id'] as String,
      plate: (json['plate'] as num).toInt(),
      name: json['name'] as String,
      country: json['country'] as String,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      tz: json['tz'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plate': plate,
        'name': name,
        'country': country,
        'lat': lat,
        'lon': lon,
        'tz': tz,
      };
}

enum PrayerSlotKey {
  fajr('İmsak'),
  sunrise('Güneş'),
  dhuhr('Öğle'),
  asr('İkindi'),
  maghrib('Akşam'),
  isha('Yatsı');

  const PrayerSlotKey(this.labelTr);
  final String labelTr;
}

class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.civilDate,
    required this.timesUtc,
    required this.localTimes,
    required this.utcOffset,
  });

  final DateTime civilDate;
  final Map<PrayerSlotKey, DateTime> timesUtc;
  final Map<PrayerSlotKey, DateTime> localTimes;
  final Duration utcOffset;

  String formatLocal(PrayerSlotKey key) {
    final t = localTimes[key]!;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

enum AlarmSoundType {
  ezan('Ezan Zili'),
  chime('Kısa Uyarı'),
  silent('Sessiz Bildirim');

  const AlarmSoundType(this.labelTr);
  final String labelTr;
}

class PrayerAlarmSetting {
  const PrayerAlarmSetting({
    required this.enabled,
    required this.soundType,
    required this.preReminderMinutes,
  });

  final bool enabled;
  final AlarmSoundType soundType;
  final int preReminderMinutes;

  PrayerAlarmSetting copyWith({
    bool? enabled,
    AlarmSoundType? soundType,
    int? preReminderMinutes,
  }) {
    return PrayerAlarmSetting(
      enabled: enabled ?? this.enabled,
      soundType: soundType ?? this.soundType,
      preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'soundType': soundType.name,
        'preReminderMinutes': preReminderMinutes,
      };

  factory PrayerAlarmSetting.fromJson(Map<String, dynamic> json) {
    final soundName = json['soundType'] as String? ?? 'ezan';
    final sound = AlarmSoundType.values.firstWhere(
      (s) => s.name == soundName,
      orElse: () => AlarmSoundType.ezan,
    );
    return PrayerAlarmSetting(
      enabled: json['enabled'] as bool? ?? true,
      soundType: sound,
      preReminderMinutes: (json['preReminderMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}
