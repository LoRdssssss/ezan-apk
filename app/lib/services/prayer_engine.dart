import 'package:adhan_dart/adhan_dart.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';

class PrayerEngine {
  const PrayerEngine();

  /// Returns the UTC offset for supported IANA time zones at the given civil date.
  static Duration utcOffsetForZone(String timeZone, DateTime civilDate) {
    if (timeZone == 'Europe/Istanbul' || timeZone == 'Asia/Riyadh') {
      return const Duration(hours: 3);
    }
    if (timeZone == 'Europe/Berlin' || timeZone == 'Europe/Amsterdam') {
      return _isEuDst(civilDate) ? const Duration(hours: 2) : const Duration(hours: 1);
    }
    if (timeZone == 'Europe/London') {
      return _isEuDst(civilDate) ? const Duration(hours: 1) : Duration.zero;
    }
    if (timeZone == 'America/New_York') {
      return _isUsDst(civilDate) ? const Duration(hours: -4) : const Duration(hours: -5);
    }
    return DateTime(civilDate.year, civilDate.month, civilDate.day, 12).timeZoneOffset;
  }

  static bool _isEuDst(DateTime civilDate) {
    final y = civilDate.year;
    final start = _lastSundayOfMonth(y, 3);
    final end = _lastSundayOfMonth(y, 10);
    final d = DateTime.utc(y, civilDate.month, civilDate.day);
    return !d.isBefore(start) && d.isBefore(end);
  }

  static bool _isUsDst(DateTime civilDate) {
    final y = civilDate.year;
    final start = _nthSundayOfMonth(y, 3, 2);
    final end = _nthSundayOfMonth(y, 11, 1);
    final d = DateTime.utc(y, civilDate.month, civilDate.day);
    return !d.isBefore(start) && d.isBefore(end);
  }

  static DateTime _lastSundayOfMonth(int year, int month) {
    final nextMonth = month == 12 ? DateTime.utc(year + 1, 1, 1) : DateTime.utc(year, month + 1, 1);
    var d = nextMonth.subtract(const Duration(days: 1));
    while (d.weekday != DateTime.sunday) {
      d = d.subtract(const Duration(days: 1));
    }
    return d;
  }

  static DateTime _nthSundayOfMonth(int year, int month, int n) {
    var d = DateTime.utc(year, month, 1);
    while (d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d.add(Duration(days: 7 * (n - 1)));
  }

  static CalculationParameters diyanetParameters() {
    final params = CalculationMethodParameters.turkiye();
    params.madhab = Madhab.shafi;
    params.highLatitudeRule = HighLatitudeRule.middleOfTheNight;
    params.rounding = Rounding.nearest;
    return params;
  }

  DailyPrayerTimes calculateForDay(DateTime civilDate, CityLocation city) {
    final utcDay = DateTime.utc(civilDate.year, civilDate.month, civilDate.day, 12);
    final pt = PrayerTimes(
      date: utcDay,
      coordinates: Coordinates(city.lat, city.lon),
      calculationParameters: diyanetParameters(),
      precision: false,
    );
    final offset = utcOffsetForZone(city.tz, civilDate);

    final utcMap = <PrayerSlotKey, DateTime>{
      PrayerSlotKey.fajr: pt.fajr.toUtc(),
      PrayerSlotKey.sunrise: pt.sunrise.toUtc(),
      PrayerSlotKey.dhuhr: pt.dhuhr.toUtc(),
      PrayerSlotKey.asr: pt.asr.toUtc(),
      PrayerSlotKey.maghrib: pt.maghrib.toUtc(),
      PrayerSlotKey.isha: pt.isha.toUtc(),
    };
    final localMap = utcMap.map((k, v) => MapEntry(k, v.add(offset)));
    return DailyPrayerTimes(
      civilDate: DateTime(civilDate.year, civilDate.month, civilDate.day),
      timesUtc: utcMap,
      localTimes: localMap,
      utcOffset: offset,
    );
  }

  List<DailyPrayerTimes> calculateRange(DateTime startCivil, int days, CityLocation city) {
    return List.generate(days, (i) {
      final d = DateTime(startCivil.year, startCivil.month, startCivil.day + i);
      return calculateForDay(d, city);
    });
  }

  double calculateQiblaBearing(double lat, double lon) {
    return Qibla.qibla(Coordinates(lat, lon));
  }

  /// Returns a non-null Turkish warning string if [nowUtc] is inside a Kerahat window.
  String? kerahatWarning(DateTime nowUtc, DailyPrayerTimes today) {
    final sunrise = today.timesUtc[PrayerSlotKey.sunrise]!;
    final dhuhr = today.timesUtc[PrayerSlotKey.dhuhr]!;
    final maghrib = today.timesUtc[PrayerSlotKey.maghrib]!;

    if (!nowUtc.isBefore(sunrise) && nowUtc.isBefore(sunrise.add(const Duration(minutes: 45)))) {
      return 'Kerahat vakti (İşrak sonrası güneşin yükselme süresi)';
    }
    if (!nowUtc.isBefore(dhuhr.subtract(const Duration(minutes: 45))) && nowUtc.isBefore(dhuhr)) {
      return 'Kerahat vakti (Zeval / Öğle öncesi)';
    }
    if (!nowUtc.isBefore(maghrib.subtract(const Duration(minutes: 45))) && nowUtc.isBefore(maghrib)) {
      return 'Kerahat vakti (İkindi sonu / Akşama yakın)';
    }
    return null;
  }

  /// Converts a civil Gregorian date to an approximate tabular Islamic (Hijri) label.
  static String approximateHijriDate(DateTime civilDate) {
    const months = [
      'Muharrem',
      'Safer',
      'Rebiülevvel',
      'Rebiülahir',
      'Cemaziyelevvel',
      'Cemaziyelahir',
      'Recep',
      'Şaban',
      'Ramazan',
      'Şevval',
      'Zilkade',
      'Zilhicce',
    ];
    final y = civilDate.year;
    final m = civilDate.month;
    final d = civilDate.day;
    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;
    final jd = d + ((153 * mm + 2) ~/ 5) + 365 * yy + (yy ~/ 4) - (yy ~/ 100) + (yy ~/ 400) - 32045;
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
    final hMonth = (24 * l) ~/ 709;
    final hDay = l - (709 * hMonth) ~/ 24;
    final hYear = 30 * n + j - 30;
    final monthName = months[(hMonth - 1).clamp(0, 11)];
    return '$hDay $monthName $hYear';
  }
}
