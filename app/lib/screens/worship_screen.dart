import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:vakit_rehberi/services/app_state.dart';

class WorshipScreen extends StatefulWidget {
  const WorshipScreen({super.key, required this.state});
  final AppState state;

  @override
  State<WorshipScreen> createState() => _WorshipScreenState();
}

class _WorshipScreenState extends State<WorshipScreen> {
  String _selectedZikirId = 'subhanallah';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final zikirList = state.zikirItems;
    final activeZikir = zikirList.isEmpty
        ? null
        : zikirList.firstWhere(
            (z) => z.id == _selectedZikirId,
            orElse: () => zikirList.first,
          );
    final currentCount = activeZikir != null ? (state.zikirCounts[activeZikir.id] ?? 0) : 0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Zikir & İbadet'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Zikirmatik'),
              Tab(text: 'Kaza Takibi'),
              Tab(text: 'Hadis / Dua / Kuran'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (zikirList.isNotEmpty)
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: activeZikir!.id,
                    decoration: const InputDecoration(
                      labelText: 'Zikir Seçimi',
                      border: OutlineInputBorder(),
                    ),
                    items: zikirList
                        .map((z) => DropdownMenuItem(value: z.id, child: Text('${z.title} (Hedef: ${z.defaultTarget})')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedZikirId = v);
                    },
                  ),
                const SizedBox(height: 16),
                if (activeZikir != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            activeZikir.arabic,
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            activeZikir.meaningTr,
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '$currentCount / ${activeZikir.defaultTarget}',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 84,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await HapticFeedback.lightImpact();
                                await state.incrementZikir(activeZikir.id);
                              },
                              icon: const Icon(Icons.touch_app, size: 30),
                              label: const Text('Zikir Say (+1)', style: TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => state.resetZikir(activeZikir.id),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Sıfırla'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Kaza borçlarınız cihazda saklanır; internete gönderilmez.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                ...state.kazaCounts.entries.map((entry) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(entry.key, style: Theme.of(context).textTheme.titleLarge),
                          ),
                          IconButton.outlined(
                            tooltip: '${entry.key} azalt',
                            onPressed: () => state.adjustKaza(entry.key, -1),
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '${entry.value}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                            ),
                          ),
                          IconButton.filled(
                            tooltip: '${entry.key} artır',
                            onPressed: () => state.adjustKaza(entry.key, 1),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('İçerik Lisans & İlahiyatçı Onayı (K5)', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Text(
                          state.hadithPoolNotice.isNotEmpty
                              ? state.hadithPoolNotice
                              : 'Yazılı lisansı ve ilahiyatçı onayı doğrulanmamış hadis, dua ve Kuran meali metinleri eklenmemiştir.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Kayıt defteri: docs/LICENSES.md • Kuran tam modülü V1 yol haritasındadır.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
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
