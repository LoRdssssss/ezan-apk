import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/models/prayer_models.dart';
import 'package:vakit_rehberi/services/app_state.dart';
import 'package:vakit_rehberi/services/prayer_engine.dart';

class ImsakiyeScreen extends StatefulWidget {
  const ImsakiyeScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ImsakiyeScreen> createState() => _ImsakiyeScreenState();
}

class _ImsakiyeScreenState extends State<ImsakiyeScreen> {
  int _horizonDays = 30;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final days = widget.state.imsakiyeDays(start, _horizonDays);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${widget.state.selectedCity.name} • İmsakiye'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Çevrimdışı İmsakiye'),
              Tab(text: 'Dini Günler'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('30 Gün'),
                        selected: _horizonDays == 30,
                        onSelected: (_) => setState(() => _horizonDays = 30),
                      ),
                      ChoiceChip(
                        label: const Text('365 Gün (1 Yıl)'),
                        selected: _horizonDays == 365,
                        onSelected: (_) => setState(() => _horizonDays = 365),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: days.length,
                    itemBuilder: (_, idx) {
                      final d = days[idx];
                      final dateStr =
                          '${d.civilDate.day.toString().padLeft(2, '0')}.${d.civilDate.month.toString().padLeft(2, '0')}.${d.civilDate.year}';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$dateStr • ${PrayerEngine.approximateHijriDate(d.civilDate)}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 14,
                                runSpacing: 4,
                                children: PrayerSlotKey.values
                                    .map((k) => Text('${k.labelTr}: ${d.formatLocal(k)}'))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.state.religiousDays.length,
              itemBuilder: (_, idx) {
                final ev = widget.state.religiousDays[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    minTileHeight: 64,
                    title: Text(ev.name, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text('${ev.date} • ${ev.hijri} (${ev.source})'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
