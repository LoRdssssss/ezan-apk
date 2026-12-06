import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/services/app_state.dart';

class AlarmHealthScreen extends StatelessWidget {
  const AlarmHealthScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final health = state.alarmHealth;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Alarm & Bildirim Sağlığı')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sistem Durumu: ${health.status}', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    _CheckRow(ok: health.canScheduleExactAlarms, label: 'Kesin Alarm İzni (setAlarmClock)'),
                    _CheckRow(ok: health.notificationsEnabled, label: 'Bildirim İzni'),
                    _CheckRow(ok: health.batteryIgnored, label: 'Pil Optimizasyonu Muafiyeti (${health.oemBrand})'),
                    const SizedBox(height: 8),
                    Text('Kurulu yaklaşan alarm sayısı: ${health.armedCount}'),
                    const SizedBox(height: 8),
                    Text(health.oemGuidance, style: Theme.of(context).textTheme.bodyMedium),
                    if (health.warning != null) ...[
                      const SizedBox(height: 8),
                      Text(health.warning!, style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await state.requestNotificationPermission();
                    final ts = await state.triggerTestAlarm();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ts > 0 ? 'Test alarmı 10 saniye sonraya kuruldu.' : 'Kesin alarm izni verilmeden kurulamadı.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('+10 sn Test Alarmı Kur'),
                ),
                OutlinedButton.icon(
                  onPressed: state.stopAlarm,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Çalan Alarmı Durdur'),
                ),
                OutlinedButton.icon(
                  onPressed: state.openExactAlarmSettings,
                  icon: const Icon(Icons.alarm),
                  label: const Text('Kesin Alarm Ayarı'),
                ),
                OutlinedButton.icon(
                  onPressed: state.openBatterySettings,
                  icon: const Icon(Icons.battery_saver),
                  label: const Text('Pil / Autostart Ayarı'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await state.syncNativeAlarmsAndWidget();
                    await state.refreshAlarmHealth();
                  },
                  icon: const Icon(Icons.sync),
                  label: const Text('Alarmları Yenile'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Vakit Bazında Alarm Ayarları', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...PrayerSlotKey.values.map((slot) {
              final cfg = state.alarmSettings[slot]!;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(slot.labelTr, style: Theme.of(context).textTheme.titleMedium),
                        value: cfg.enabled,
                        onChanged: (val) => state.updatePrayerAlarm(slot, cfg.copyWith(enabled: val)),
                      ),
                      if (cfg.enabled) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ...AlarmSoundType.values.map((st) => ChoiceChip(
                                  label: Text(st.labelTr),
                                  selected: cfg.soundType == st,
                                  onSelected: (_) => state.updatePrayerAlarm(slot, cfg.copyWith(soundType: st)),
                                )),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Ön hatırlatma:'),
                            for (final min in [0, 10, 15, 30])
                              ChoiceChip(
                                label: Text(min == 0 ? 'Yok' : '$min dk'),
                                selected: cfg.preReminderMinutes == min,
                                onSelected: (_) =>
                                    state.updatePrayerAlarm(slot, cfg.copyWith(preReminderMinutes: min)),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            if (health.recentLogs.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Yerel Alarm Günlüğü (Son Kayıtlar)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    health.recentLogs.join('\n'),
                    style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.ok, required this.label});
  final bool ok;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = ok ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle : Icons.error, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
