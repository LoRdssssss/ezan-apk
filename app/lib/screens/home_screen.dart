import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/screens/alarm_health_screen.dart';
import 'package:vakit_rehberi/screens/imsakiye_screen.dart';
import 'package:vakit_rehberi/screens/qibla_screen.dart';
import 'package:vakit_rehberi/screens/simple_mode_view.dart';
import 'package:vakit_rehberi/screens/worship_screen.dart';
import 'package:vakit_rehberi/services/app_state.dart';
import 'package:vakit_rehberi/services/prayer_engine.dart';
import 'package:vakit_rehberi/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _ticker;
  DateTime _nowUtc = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _nowUtc = DateTime.now().toUtc());
      }
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final safe = d.isNegative ? Duration.zero : d;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _openCityPicker() async {
    if (widget.state.simpleModeLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Basit Mod kilidi açık. Ayarları değiştirmek için kilidi kaldırın.')),
      );
      return;
    }
    final picked = await showModalBottomSheet<CityLocation>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CityPickerSheet(state: widget.state),
    );
    if (picked != null) {
      await widget.state.selectCity(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final info = state.currentAndNext(_nowUtc);
    final remaining = info.nextUtc.difference(_nowUtc);
    final kerahat = state.kerahatWarningNow(_nowUtc);
    final hijri = PrayerEngine.approximateHijriDate(info.todayTimes.civilDate);

    if (state.simpleMode) {
      return SimpleModeView(
        state: state,
        info: info,
        remainingText: _formatCountdown(remaining),
        hijriLabel: hijri,
        kerahatWarning: kerahat,
        onOpenAlarmHealth: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AlarmHealthScreen(state: state)),
          );
        },
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final healthOk = state.alarmHealth.status == 'OK';

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          button: true,
          label: 'Şehir seç: ${state.selectedCity.name}',
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _openCityPicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_outlined, color: scheme.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      state.selectedCity.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Basit Modu aç',
            child: IconButton(
              tooltip: 'Basit Mod (60+ Yaş)',
              iconSize: 28,
              onPressed: () => state.toggleSimpleMode(true),
              icon: const Icon(Icons.accessibility_new),
            ),
          ),
          Semantics(
            button: true,
            label: state.darkMode ? 'Açık temaya geç' : 'Karanlık temaya geç',
            child: IconButton(
              tooltip: 'Tema',
              onPressed: () => state.toggleDarkMode(!state.darkMode),
              icon: Icon(state.darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeroCountdownCard(
              currentLabel: info.current.labelTr,
              nextLabel: info.next.labelTr,
              countdownText: _formatCountdown(remaining),
              hijriLabel: hijri,
              methodNote: 'Diyanet yöntemi (cihazda hesaplanır)',
            ),
            if (kerahat != null) ...[
              const SizedBox(height: 12),
              _BannerCard(
                color: state.darkMode ? AppTheme.darkWarning : AppTheme.lightWarning,
                icon: Icons.warning_amber_rounded,
                text: kerahat,
              ),
            ],
            if (!healthOk) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AlarmHealthScreen(state: state)),
                ),
                child: _BannerCard(
                  color: scheme.error,
                  icon: Icons.notifications_off_outlined,
                  text: state.alarmHealth.warning ?? 'Alarm veya bildirim izni eksik. Kontrol etmek için dokunun.',
                ),
              ),
            ],
            const SizedBox(height: 16),
            ...PrayerSlotKey.values.map((slot) {
              final isNext = slot == info.next;
              final isCurrent = slot == info.current;
              final timeText = info.todayTimes.formatLocal(slot);
              final alarmCfg = state.alarmSettings[slot]!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Semantics(
                  label: '${slot.labelTr} vakti $timeText',
                  child: Card(
                    color: isNext ? scheme.primary.withValues(alpha: 0.12) : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isNext ? scheme.primary : scheme.outline.withValues(alpha: 0.2),
                        width: isNext ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  slot.labelTr,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        color: isNext ? scheme.primary : null,
                                      ),
                                ),
                                if (isCurrent)
                                  Chip(
                                    label: const Text('Şu an'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                if (isNext)
                                  Chip(
                                    label: const Text('Sıradaki'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            alarmCfg.enabled
                                ? (alarmCfg.soundType == AlarmSoundType.silent
                                    ? Icons.notifications_outlined
                                    : Icons.volume_up_outlined)
                                : Icons.notifications_off_outlined,
                            size: 22,
                            color: alarmCfg.enabled ? scheme.primary : scheme.outline,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            timeText,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                  color: isNext ? scheme.primary : null,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            Text('Araçlar', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _NavActionButton(
                  icon: Icons.calendar_month_outlined,
                  label: 'İmsakiye & Dini Günler',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ImsakiyeScreen(state: state)),
                  ),
                ),
                _NavActionButton(
                  icon: Icons.explore_outlined,
                  label: 'Kıble Pusulası',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => QiblaScreen(state: state)),
                  ),
                ),
                _NavActionButton(
                  icon: Icons.mosque_outlined,
                  label: 'Zikir & İbadet',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => WorshipScreen(state: state)),
                  ),
                ),
                _NavActionButton(
                  icon: Icons.alarm_on_outlined,
                  label: 'Alarm & Sağlık',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AlarmHealthScreen(state: state)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCountdownCard extends StatelessWidget {
  const _HeroCountdownCard({
    required this.currentLabel,
    required this.nextLabel,
    required this.countdownText,
    required this.hijriLabel,
    required this.methodNote,
  });

  final String currentLabel;
  final String nextLabel;
  final String countdownText;
  final String hijriLabel;
  final String methodNote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '$nextLabel vaktine kalan',
                  style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.9), fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(
                  '• Aktif: $currentLabel',
                  style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.8), fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              countdownText,
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 42,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$hijriLabel • $methodNote',
              style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85), fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.color, required this.icon, required this.text});
  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavActionButton extends StatelessWidget {
  const _NavActionButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 160, minHeight: 56),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}

class _CityPickerSheet extends StatefulWidget {
  const _CityPickerSheet({required this.state});
  final AppState state;

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  String _query = '';
  bool _locating = false;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.state.cities.where((c) {
      if (_query.isEmpty) return true;
      return c.name.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('İl / Şehir Seçimi (İnternetsiz)', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _locating
                    ? null
                    : () async {
                        setState(() => _locating = true);
                        final nearest = await widget.state.selectNearestCityByOfflineGps();
                        if (!context.mounted) return;
                        setState(() => _locating = false);
                        if (nearest != null) {
                          Navigator.of(context).pop(nearest);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Cihaz konumu alınamadı; listeden seçebilirsiniz.')),
                          );
                        }
                      },
                icon: const Icon(Icons.my_location),
                label: Text(_locating ? 'Konum okunuyor…' : 'Cihaz GPS ile En Yakın İli Bul (Cihazdan Çıkmaz)'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'İl veya şehir ara (81 il + yurt dışı)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: filtered.length,
                itemBuilder: (_, idx) {
                  final city = filtered[idx];
                  final selected = city.id == widget.state.selectedCity.id;
                  return ListTile(
                    minTileHeight: 56,
                    title: Text('${city.name} (${city.country})'),
                    trailing: selected ? const Icon(Icons.check_circle) : null,
                    onTap: () => Navigator.of(context).pop(city),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
