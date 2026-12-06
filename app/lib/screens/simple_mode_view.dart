import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/services/app_state.dart';

class SimpleModeView extends StatelessWidget {
  const SimpleModeView({
    super.key,
    required this.state,
    required this.info,
    required this.remainingText,
    required this.hijriLabel,
    required this.kerahatWarning,
    required this.onOpenAlarmHealth,
  });

  final AppState state;
  final ({PrayerSlotKey current, PrayerSlotKey next, DateTime nextUtc, DailyPrayerTimes todayTimes}) info;
  final String remainingText;
  final String hijriLabel;
  final String? kerahatWarning;
  final VoidCallback onOpenAlarmHealth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('${state.selectedCity.name} • Basit Mod'),
        actions: [
          IconButton(
            tooltip: state.simpleModeLocked ? 'Kilitli' : 'Kilitle',
            onPressed: () => state.toggleSimpleModeLock(!state.simpleModeLocked),
            icon: Icon(state.simpleModeLocked ? Icons.lock : Icons.lock_open),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              color: scheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${info.next.labelTr} vaktine',
                      style: TextStyle(color: scheme.onPrimary, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      remainingText,
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(hijriLabel, style: TextStyle(color: scheme.onPrimary, fontSize: 18)),
                  ],
                ),
              ),
            ),
            if (kerahatWarning != null) ...[
              const SizedBox(height: 12),
              Card(
                color: Colors.amber.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    kerahatWarning!,
                    style: const TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            ...PrayerSlotKey.values.map((slot) {
              final isNext = slot == info.next;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: isNext ? scheme.primary.withValues(alpha: 0.14) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            slot.labelTr,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                              color: isNext ? scheme.primary : null,
                            ),
                          ),
                        ),
                        Text(
                          info.todayTimes.formatLocal(slot),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isNext ? scheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onOpenAlarmHealth,
              icon: const Icon(Icons.alarm_on),
              label: const Text('Alarm Durumu ve Test'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: state.simpleModeLocked
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ayar kilidi açık. Önce sağ üstten kilidi açın.')),
                      );
                    }
                  : () => state.toggleSimpleMode(false),
              icon: const Icon(Icons.close_fullscreen),
              label: const Text('Normal Görünüme Dön'),
            ),
          ],
        ),
      ),
    );
  }
}
