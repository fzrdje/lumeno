import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/journal_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/screens/journal_editor_screen.dart';
import 'package:lumeno/theme/app_theme.dart';
import 'package:lumeno/widgets/day_log_sheet.dart';
import 'package:lumeno/widgets/info_card.dart';
import 'package:lumeno/widgets/mood_check_in.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store, required this.journal});
  final CycleStore store;
  final JournalStore journal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final t = today();
    final firstName = store.name.trim().split(' ').first;

    final header = [
      Text(
          store.isBirthdayToday
              ? 'Happy birthday${firstName.isEmpty ? '' : ', $firstName'} 🎂'
              : (firstName.isEmpty ? 'Hello' : 'Hello, $firstName'),
          style: theme.textTheme.headlineMedium),
      Text(fmtLong(t),
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.secondary)),
      const SizedBox(height: 20),
    ];

    final writeButton = OutlinedButton.icon(
      icon: const Icon(Icons.edit_outlined),
      label: const Text('Write in my journal'),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => JournalEditorScreen(journal: journal)),
      ),
    );


    if (!store.cycleTracking) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ...header,
          MoodCheckIn(journal: journal),
          const SizedBox(height: 16),
          writeButton,
        ],
      );
    }

    final cc = CycleColors.of(context);
    final type = store.typeOf(t);
    final onPeriod = type == DayType.period;
    final next = store.nextPeriodStart;

    String big, small;
    if (store.periods.isEmpty) {
      big = 'Hi!';
      small = 'Log your first period\nto start predictions';
    } else if (onPeriod) {
      final p = store.periodOn(t)!;
      big = 'Day ${daysBetween(p.start, t) + 1}';
      small = 'of your period';
    } else {
      final n = daysBetween(t, next!);
      if (n > 0) {
        big = '$n';
        small = n == 1 ? 'day until\nyour period' : 'days until\nyour period';
      } else if (n == 0) {
        big = 'Today';
        small = 'period expected';
      } else {
        big = '${-n}';
        small = -n == 1 ? 'day late' : 'days late';
      }
    }

    final ringColor = switch (type) {
      DayType.period => cc.period,
      DayType.fertile || DayType.ovulation => cc.ovulation,
      _ => scheme.secondary.withValues(alpha: 0.5),
    };

    final chance = switch (type) {
      DayType.ovulation => 'Peak',
      DayType.fertile => 'High',
      _ => 'Low',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        ...header,
        Center(
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              border: Border.all(color: ringColor, width: 10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(big, style: theme.textTheme.displayMedium),
                Text(small,
                    textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (store.periods.isNotEmpty)
          Row(
            children: [
              InfoCard(
                  label: 'Cycle day',
                  value: '${daysBetween(store.periods.last.start, t) + 1}'),
              InfoCard(label: 'Next period', value: fmt(next!)),
              InfoCard(label: 'Fertility', value: chance),
            ],
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: Icon(onPeriod ? Icons.remove_circle_outline : Icons.water_drop),
          label: Text(onPeriod ? 'Remove period for today' : 'Period started today'),
          onPressed: () => store.togglePeriod(t),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_note),
          label: const Text('Log symptoms & notes'),
          onPressed: () => showDaySheet(context, store, t),
        ),
        const SizedBox(height: 20),
        MoodCheckIn(journal: journal),
        const SizedBox(height: 16),
        writeButton,
        const SizedBox(height: 24),
        Text(
          'Predictions are estimates based on your history and are not a form of contraception.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}