import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/models/worship_models.dart';
import 'package:vakit_rehberi/services/native_bridge.dart';
import 'package:vakit_rehberi/services/prayer_engine.dart';

class AppState extends ChangeNotifier {
  AppState({
    PrayerEngine? engine,
    NativeBridge? bridge,
  })  : _engine = engine ?? const PrayerEngine(),
        _bridge = bridge ?? NativeBridge();

  final PrayerEngine _engine;
  final NativeBridge _bridge;

  static const CityLocation defaultCity = CityLocation(
    id: 'istanbul',
    plate: 34,
    name: 'İstanbul',
    country: 'TR',
    lat: 41.0082,
    lon: 28.9784,
    tz: 'Europe/Istanbul',
  );

  List<CityLocation> cities = [defaultCity];
  List<ZikirItem> zikirItems = [];
  List<ReligiousDayEvent> religiousDays = [];
  String hadithPoolNotice = '';

  CityLocation selectedCity = defaultCity;
  bool simpleMode = false;
  bool simpleModeLocked = false;
  bool darkMode = false;
  Map<PrayerSlotKey, PrayerAlarmSetting> alarmSettings = {
    for (final key in PrayerSlotKey.values)
      key: PrayerAlarmSetting(
        enabled: key != PrayerSlotKey.sunrise,
        soundType: key == PrayerSlotKey.sunrise ? AlarmSoundType.chime : AlarmSoundType.ezan,
        preReminderMinutes: 0,
      ),
  };

  Map<String, int> zikirCounts = {};
  Map<String, int> kazaCounts = {
    'Sabah': 0,
    'Öğle': 0,
    'İkindi': 0,
    'Akşam': 0,
    'Yatsı': 0,
    'Vitir': 0,
  };

  AlarmHealthStatus alarmHealth = AlarmHealthStatus.fallback();
  bool initialized = false;

  Future<void> initialize() async {
    await _loadBundledContent();
    await _loadPreferences();
    initialized = true;
    notifyListeners();
    await syncNativeAlarmsAndWidget();
    await refreshAlarmHealth();
  }

  Future<void> _loadBundledContent() async {
    try {
      final citiesRaw = await rootBundle.loadString('assets/content/cities_tr.json');
      final citiesJson = jsonDecode(citiesRaw) as Map<String, dynamic>;
      cities = (citiesJson['cities'] as List<dynamic>)
          .map((e) => CityLocation.fromJson(e as Map<String, dynamic>))
          .toList();

      final zikirRaw = await rootBundle.loadString('assets/content/zikirler.json');
      final zikirJson = jsonDecode(zikirRaw) as Map<String, dynamic>;
      zikirItems = (zikirJson['items'] as List<dynamic>)
          .map((e) => ZikirItem.fromJson(e as Map<String, dynamic>))
          .toList();

      final daysRaw = await rootBundle.loadString('assets/content/dini_gunler.json');
      final daysJson = jsonDecode(daysRaw) as Map<String, dynamic>;
      religiousDays = (daysJson['events'] as List<dynamic>)
          .map((e) => ReligiousDayEvent.fromJson(e as Map<String, dynamic>))
          .toList();

      final hadithRaw = await rootBundle.loadString('assets/content/hadis_dua_pool.json');
      final hadithJson = jsonDecode(hadithRaw) as Map<String, dynamic>;
      hadithPoolNotice = hadithJson['noticeTr'] as String? ?? '';
    } catch (_) {
      // Safe fallback during isolated widget tests.
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    simpleMode = prefs.getBool('simpleMode') ?? false;
    simpleModeLocked = prefs.getBool('simpleModeLocked') ?? false;
    darkMode = prefs.getBool('darkMode') ?? false;

    final cityId = prefs.getString('selectedCityId');
    if (cityId != null) {
      selectedCity = cities.firstWhere((c) => c.id == cityId, orElse: () => defaultCity);
    }

    final alarmRaw = prefs.getString('alarmSettings');
    if (alarmRaw != null) {
      final decoded = jsonDecode(alarmRaw) as Map<String, dynamic>;
      for (final key in PrayerSlotKey.values) {
        final item = decoded[key.name];
        if (item is Map<String, dynamic>) {
          alarmSettings[key] = PrayerAlarmSetting.fromJson(item);
        }
      }
    }

    final zikirRaw = prefs.getString('zikirCounts');
    if (zikirRaw != null) {
      final decoded = jsonDecode(zikirRaw) as Map<String, dynamic>;
      zikirCounts = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    }

    final kazaRaw = prefs.getString('kazaCounts');
    if (kazaRaw != null) {
      final decoded = jsonDecode(kazaRaw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        kazaCounts[entry.key] = (entry.value as num).toInt();
      }
    }
  }

  DailyPrayerTimes prayerTimesFor(DateTime civilDate) => _engine.calculateForDay(civilDate, selectedCity);

  List<DailyPrayerTimes> imsakiyeDays(DateTime start, int days) => _engine.calculateRange(start, days, selectedCity);

  double qiblaBearing() => _engine.calculateQiblaBearing(selectedCity.lat, selectedCity.lon);

  String? kerahatWarningNow(DateTime nowUtc) {
    final localToday = nowUtc.add(PrayerEngine.utcOffsetForZone(selectedCity.tz, nowUtc));
    final todayTimes = prayerTimesFor(DateTime(localToday.year, localToday.month, localToday.day));
    return _engine.kerahatWarning(nowUtc, todayTimes);
  }

  ({PrayerSlotKey current, PrayerSlotKey next, DateTime nextUtc, DailyPrayerTimes todayTimes}) currentAndNext(
    DateTime nowUtc,
  ) {
    final offset = PrayerEngine.utcOffsetForZone(selectedCity.tz, nowUtc);
    final localNow = nowUtc.add(offset);
    final civilToday = DateTime(localNow.year, localNow.month, localNow.day);
    final todayTimes = prayerTimesFor(civilToday);

    PrayerSlotKey current = PrayerSlotKey.isha;
    for (final slot in PrayerSlotKey.values) {
      final slotUtc = todayTimes.timesUtc[slot]!;
      if (nowUtc.isBefore(slotUtc)) {
        return (current: current, next: slot, nextUtc: slotUtc, todayTimes: todayTimes);
      }
      current = slot;
    }
    final tomorrowTimes = prayerTimesFor(civilToday.add(const Duration(days: 1)));
    return (
      current: PrayerSlotKey.isha,
      next: PrayerSlotKey.fajr,
      nextUtc: tomorrowTimes.timesUtc[PrayerSlotKey.fajr]!,
      todayTimes: todayTimes,
    );
  }

  Future<void> selectCity(CityLocation city) async {
    selectedCity = city;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedCityId', city.id);
    notifyListeners();
    await syncNativeAlarmsAndWidget();
  }

  Future<CityLocation?> selectNearestCityByOfflineGps() async {
    final pos = await _bridge.getLastKnownLocation();
    if (pos == null || cities.isEmpty) return null;
    CityLocation best = cities.first;
    double bestDist = double.infinity;
    for (final c in cities) {
      final d = pow(c.lat - pos.lat, 2) + pow(c.lon - pos.lon, 2);
      if (d < bestDist) {
        bestDist = d.toDouble();
        best = c;
      }
    }
    await selectCity(best);
    return best;
  }

  Future<void> toggleSimpleMode(bool value) async {
    simpleMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('simpleMode', value);
    notifyListeners();
  }

  Future<void> toggleSimpleModeLock(bool value) async {
    simpleModeLocked = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('simpleModeLocked', value);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> updatePrayerAlarm(PrayerSlotKey key, PrayerAlarmSetting setting) async {
    alarmSettings[key] = setting;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'alarmSettings',
      jsonEncode(alarmSettings.map((k, v) => MapEntry(k.name, v.toJson()))),
    );
    notifyListeners();
    await syncNativeAlarmsAndWidget();
  }

  Future<void> incrementZikir(String id) async {
    zikirCounts[id] = (zikirCounts[id] ?? 0) + 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('zikirCounts', jsonEncode(zikirCounts));
    notifyListeners();
  }

  Future<void> resetZikir(String id) async {
    zikirCounts[id] = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('zikirCounts', jsonEncode(zikirCounts));
    notifyListeners();
  }

  Future<void> adjustKaza(String name, int delta) async {
    final next = max(0, (kazaCounts[name] ?? 0) + delta);
    kazaCounts[name] = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('kazaCounts', jsonEncode(kazaCounts));
    notifyListeners();
  }

  Future<void> syncNativeAlarmsAndWidget() async {
    final nowUtc = DateTime.now().toUtc();
    final offset = PrayerEngine.utcOffsetForZone(selectedCity.tz, nowUtc);
    final localToday = nowUtc.add(offset);
    final start = DateTime(localToday.year, localToday.month, localToday.day);
    final days = _engine.calculateRange(start, 7, selectedCity);

    final alarms = <Map<String, dynamic>>[];
    int nextId = 1000;
    for (final day in days) {
      for (final slot in PrayerSlotKey.values) {
        final cfg = alarmSettings[slot]!;
        if (!cfg.enabled) continue;
        final utcInstant = day.timesUtc[slot]!;
        if (utcInstant.isAfter(nowUtc)) {
          alarms.add({
            'id': nextId++,
            'prayerKey': slot.name,
            'label': slot.labelTr,
            'triggerAtMillis': utcInstant.millisecondsSinceEpoch,
            'soundType': cfg.soundType.name,
            'isPreReminder': false,
          });
        }
        if (cfg.preReminderMinutes > 0) {
          final preInstant = utcInstant.subtract(Duration(minutes: cfg.preReminderMinutes));
          if (preInstant.isAfter(nowUtc)) {
            alarms.add({
              'id': nextId++,
              'prayerKey': '${slot.name}_pre',
              'label': '${slot.labelTr} (${cfg.preReminderMinutes} dk kaldı)',
              'triggerAtMillis': preInstant.millisecondsSinceEpoch,
              'soundType': 'chime',
              'isPreReminder': true,
            });
          }
        }
      }
    }

    await _bridge.scheduleAlarms(alarms);

    final status = currentAndNext(nowUtc);
    final nextLocal = status.nextUtc.add(offset);
    final hh = nextLocal.hour.toString().padLeft(2, '0');
    final mm = nextLocal.minute.toString().padLeft(2, '0');
    final t = status.todayTimes;
    final widgetPayload = {
      'cityName': selectedCity.name,
      'dateLabel': PrayerEngine.approximateHijriDate(start),
      'nextPrayerLabel': 'Sonraki: ${status.next.labelTr}',
      'nextPrayerTime': '$hh:$mm',
      'summaryRow':
          'İms ${t.formatLocal(PrayerSlotKey.fajr)} • Öğl ${t.formatLocal(PrayerSlotKey.dhuhr)} • İkn ${t.formatLocal(PrayerSlotKey.asr)} • Akş ${t.formatLocal(PrayerSlotKey.maghrib)} • Yat ${t.formatLocal(PrayerSlotKey.isha)}',
    };
    await _bridge.updateWidgetData(widgetPayload);
  }

  Future<void> refreshAlarmHealth() async {
    alarmHealth = await _bridge.getAlarmHealth();
    notifyListeners();
  }

  Future<int> triggerTestAlarm() async {
    final res = await _bridge.triggerTestAlarm(delaySeconds: 10);
    await refreshAlarmHealth();
    return res;
  }

  Future<void> stopAlarm() => _bridge.stopAlarm();
  Future<void> requestNotificationPermission() => _bridge.requestNotificationPermission();
  Future<void> openExactAlarmSettings() => _bridge.openExactAlarmSettings();
  Future<void> openBatterySettings() => _bridge.openBatterySettings();
  Stream<CompassSample> compassStream() => _bridge.compassStream();
}
