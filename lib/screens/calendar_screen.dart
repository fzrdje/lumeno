import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/theme/app_theme.dart';
import 'package:lumeno/widgets/day_log_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});
  final CycleStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month = DateTime.utc(today().year, today().month, 1);

  void _shift(int delta) => setState(
      () => _month = DateTime.utc(_month.year, _month.month + delta, 1));

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final cc = CycleColors.of(context);
    final leading = _month.weekday - 1; // Monday first
    final daysInMonth = DateTime.utc(_month.year, _month.month + 1, 0).day;
    final t = today();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                        onPressed: () => _shift(-1),
                        icon: const Icon(Icons.chevron_left)),
                    Expanded(
                      child: Text('${monthsLong[_month.month - 1]} ${_month.year}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge),
                    ),
                    IconButton(
                        onPressed: () => _shift(1),
                        icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map((d) => Expanded(
                          child: Center(
                              child: Text(d, style: theme.textTheme.labelMedium))))
                      .toList(),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: List.generate(leading + daysInMonth, (i) {
                    if (i < leading) return const SizedBox();
                    final day =
                        DateTime.utc(_month.year, _month.month, i - leading + 1);
                    return _DayCell(
                      day: day,
                      type: store.typeOf(day),
                      isToday: day == t,
                      hasDetails: store.hasDetails(day),
                      onTap: () => showDaySheet(context, store, day),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _Legend(color: cc.period, label: 'Period', filled: true),
            _Legend(color: cc.period, label: 'Predicted', filled: false),
            _Legend(color: cc.fertile, label: 'Fertile', filled: true),
            _Legend(color: cc.ovulation, label: 'Ovulation', filled: true),
          ],
        ),
        const SizedBox(height: 12),
        Text('Tap any day to log your period, flow, symptoms or a note.',
            textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.type,
    required this.isToday,
    required this.hasDetails,
    required this.onTap,
  });

  final DateTime day;
  final DayType type;
  final bool isToday, hasDetails;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = CycleColors.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    Color? fill;
    Color? border;
    Color text = onSurface;

    switch (type) {
      case DayType.period:
        fill = cc.period;
        text = cc.onPeriod;
      case DayType.predicted:
        border = cc.period;
        fill = cc.period.withValues(alpha: 0.10);
      case DayType.fertile:
        fill = cc.fertile;
        text = cc.onFertile;
      case DayType.ovulation:
        fill = cc.ovulation;
        text = cc.onOvulation;
      case DayType.none:
        break;
    }

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: border != null
                    ? Border.all(color: border, width: 2)
                    : isToday
                        ? Border.all(color: onSurface, width: 1.5)
                        : null,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: text,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            if (hasDetails)
              Positioned(
                bottom: 4,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.filled});
  final Color color;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : color.withValues(alpha: 0.10),
            border: filled ? null : Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}