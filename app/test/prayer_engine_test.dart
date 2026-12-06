import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/services/prayer_engine.dart';

void main() {
  const engine = PrayerEngine();

  test('TEST-PRY-001: calculates 365 days offline for all 81 Turkish provinces', () {
    final citiesFile = File('../content/cities_tr.json');
    final decoded = jsonDecode(citiesFile.readAsStringSync()) as Map<String, dynamic>;
    final cities = (decoded['cities'] as List<dynamic>)
        .map((e) => CityLocation.fromJson(e as Map<String, dynamic>))
        .toList();

    final trCities = cities.where((c) => c.country == 'TR').toList();
    expect(trCities.length, 81);

    final start = DateTime(2026, 1, 1);
    for (final city in trCities) {
      final yearTimes = engine.calculateRange(start, 365, city);
      expect(yearTimes.length, 365);
      for (final day in yearTimes) {
        expect(day.utcOffset, const Duration(hours: 3));
        final fajr = day.timesUtc[PrayerSlotKey.fajr]!;
        final sunrise = day.timesUtc[PrayerSlotKey.sunrise]!;
        final dhuhr = day.timesUtc[PrayerSlotKey.dhuhr]!;
        final asr = day.timesUtc[PrayerSlotKey.asr]!;
        final maghrib = day.timesUtc[PrayerSlotKey.maghrib]!;
        final isha = day.timesUtc[PrayerSlotKey.isha]!;
        expect(fajr.isBefore(sunrise), isTrue);
        expect(sunrise.isBefore(dhuhr), isTrue);
        expect(dhuhr.isBefore(asr), isTrue);
        expect(asr.isBefore(maghrib), isTrue);
        expect(maghrib.isBefore(isha), isTrue);
      }
    }
  });

  test('TEST-PRY-001: Dart engine matches G-007 Diyanet Dec 2026 validation within 1 min', () {
    final locationsJson = jsonDecode(File('../spikes/prayer-calc/locations.json').readAsStringSync()) as Map<String, dynamic>;
    final trLocs = (locationsJson['locations'] as List<dynamic>).where((l) => l['country'] == 'TR').toList();
    expect(trLocs.length, 20);

    var exact = 0;
    var total = 0;
    var maxAbs = 0;

    for (final loc in trLocs) {
      final city = CityLocation(
        id: loc['id'] as String,
        plate: 0,
        name: loc['name'] as String,
        country: 'TR',
        lat: (loc['latitude'] as num).toDouble(),
        lon: (loc['longitude'] as num).toDouble(),
        tz: loc['timeZone'] as String,
      );
      final ref = jsonDecode(File('../research/data/prayer-ref-dec2026/${city.id}.json').readAsStringSync()) as Map<String, dynamic>;
      for (final row in ref['rows'] as List<dynamic>) {
        final parts = (row['date'] as String).split('-').map(int.parse).toList();
        final day = engine.calculateForDay(DateTime(parts[0], parts[1], parts[2]), city);
        final times = row['times'] as Map<String, dynamic>;
        for (final slot in PrayerSlotKey.values) {
          final hm = (times[slot.name] as String).split(':').map(int.parse).toList();
          final refMin = hm[0] * 60 + hm[1];
          final calcTime = day.localTimes[slot]!;
          final calcMin = calcTime.hour * 60 + calcTime.minute;
          final diff = (calcMin - refMin).abs();
          if (diff == 0) exact++;
          if (diff > maxAbs) maxAbs = diff;
          total++;
        }
      }
    }
    expect(total, 3600);
    expect(maxAbs, lessThanOrEqualTo(1));
    expect(exact, greaterThanOrEqualTo(2950));
  });

  test('TEST-FEA-001: detects kerahat windows accurately', () {
    const ist = CityLocation(
      id: 'istanbul',
      plate: 34,
      name: 'İstanbul',
      country: 'TR',
      lat: 41.0082,
      lon: 28.9784,
      tz: 'Europe/Istanbul',
    );
    final day = engine.calculateForDay(DateTime(2026, 12, 7), ist);
    final sunrise = day.timesUtc[PrayerSlotKey.sunrise]!;
    final dhuhr = day.timesUtc[PrayerSlotKey.dhuhr]!;
    final maghrib = day.timesUtc[PrayerSlotKey.maghrib]!;

    expect(engine.kerahatWarning(sunrise.add(const Duration(minutes: 10)), day), isNotNull);
    expect(engine.kerahatWarning(dhuhr.subtract(const Duration(minutes: 15)), day), isNotNull);
    expect(engine.kerahatWarning(maghrib.subtract(const Duration(minutes: 20)), day), isNotNull);
    expect(engine.kerahatWarning(dhuhr.add(const Duration(minutes: 20)), day), isNull);
  });

  test('TEST-FEA-002: calculates Qibla bearings accurately for Turkey', () {
    final istQibla = engine.calculateQiblaBearing(41.0082, 28.9784);
    final ankQibla = engine.calculateQiblaBearing(39.9334, 32.8597);
    expect(istQibla, inInclusiveRange(145.0, 155.0));
    expect(ankQibla, inInclusiveRange(155.0, 165.0));
  });
}
