import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vakit_rehberi/main.dart';
import 'package:vakit_rehberi/screens/alarm_health_screen.dart';
import 'package:vakit_rehberi/screens/imsakiye_screen.dart';
import 'package:vakit_rehberi/screens/qibla_screen.dart';
import 'package:vakit_rehberi/screens/worship_screen.dart';
import 'package:vakit_rehberi/services/app_state.dart';
import 'package:vakit_rehberi/services/native_bridge.dart';
import 'package:vakit_rehberi/theme/app_theme.dart';

class FakeNativeBridge extends NativeBridge {
  int scheduledCount = 0;

  @override
  Future<int> scheduleAlarms(List<Map<String, dynamic>> alarms) async {
    scheduledCount = alarms.length;
    return alarms.length;
  }

  @override
  Future<AlarmHealthStatus> getAlarmHealth() async => AlarmHealthStatus.fallback();

  @override
  Future<void> updateWidgetData(Map<String, dynamic> snapshot) async {}

  @override
  Stream<CompassSample> compassStream() => const Stream.empty();
}

Widget wrapAt200Scale(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 780),
        textScaler: TextScaler.linear(2.0),
      ),
      child: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TEST-UI-001: Home and Simple Mode render without overflow at 200% font scale', (tester) async {
    final state = AppState(bridge: FakeNativeBridge());
    await tester.runAsync(() => state.initialize());

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(2.0),
        ),
        child: VakitRehberiApp(state: state),
      ),
    );
    await tester.pump();

    expect(find.text('İstanbul'), findsOneWidget);
    expect(find.text('İmsak'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Yatsı'), 250);
    expect(find.text('Yatsı'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch to Simple Mode and test lock
    await tester.runAsync(() => state.toggleSimpleMode(true));
    await tester.pump();
    expect(find.textContaining('Basit Mod'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.runAsync(() => state.toggleSimpleModeLock(true));
    await tester.pump();
    final backBtn = find.text('Normal Görünüme Dön');
    await tester.scrollUntilVisible(backBtn, 250);
    await tester.tap(backBtn);
    await tester.pump();
    // Should still be in Simple Mode because lock is on!
    expect(find.textContaining('Basit Mod'), findsOneWidget);

    // Replace widget tree so HomeScreen's periodic timer is disposed cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('TEST-UI-001: Secondary screens render without overflow at 200% font scale', (tester) async {
    final state = AppState(bridge: FakeNativeBridge());
    await tester.runAsync(() => state.initialize());

    for (final screen in [
      ImsakiyeScreen(state: state),
      QiblaScreen(state: state),
      WorshipScreen(state: state),
      AlarmHealthScreen(state: state),
    ]) {
      await tester.pumpWidget(wrapAt200Scale(screen));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Overflow in ${screen.runtimeType}');
    }
  });

  testWidgets('TEST-FEA-002 & TEST-V1-001: Zikirmatik and Kaza counters persist', (tester) async {
    final state = AppState(bridge: FakeNativeBridge());
    await tester.runAsync(() => state.initialize());

    await tester.runAsync(() async {
      await state.incrementZikir('subhanallah');
      await state.incrementZikir('subhanallah');
      await state.adjustKaza('Sabah', 3);
      await state.adjustKaza('Sabah', -1);
    });
    expect(state.zikirCounts['subhanallah'], 2);
    expect(state.kazaCounts['Sabah'], 2);

    final reloaded = AppState(bridge: FakeNativeBridge());
    await tester.runAsync(() => reloaded.initialize());
    expect(reloaded.zikirCounts['subhanallah'], 2);
    expect(reloaded.kazaCounts['Sabah'], 2);
  });
}
