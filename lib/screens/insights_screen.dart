import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/theme/app_theme.dart';
import 'package:lumeno/widgets/info_card.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});
  final CycleStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cc = CycleColors.of(context);
    final periods = store.periods.reversed.toList();

    if (periods.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('No periods logged yet.\nYour history will appear here.',
              textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            InfoCard(label: 'Avg. cycle', value: '${store.avgCycle} d'),
            InfoCard(label: 'Avg. period', value: '${store.avgPeriod} d'),
            InfoCard(label: 'Logged', value: '${periods.length}'),
          ],
        ),
        const SizedBox(height: 20),
        Text('Past periods', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        ...List.generate(periods.length, (i) {
          final p = periods[i];
          final cycle = i == 0 ? null : daysBetween(p.start, periods[i - 1].start);
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: cc.period,
                child: Icon(Icons.water_drop, color: cc.onPeriod, size: 20),
              ),
              title: Text('${fmt(p.start)} – ${fmt(p.end)}, ${p.start.year}'),
              subtitle: Text('${p.length} day period'
                  '${cycle != null ? ' · $cycle day cycle' : ' · current cycle'}'),
            ),
          );
        }),
      ],
    );
  }
}