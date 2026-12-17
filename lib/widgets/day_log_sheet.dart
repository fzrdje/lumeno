import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/models.dart';

Future<void> showDaySheet(BuildContext context, CycleStore store, DateTime day) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DayLogSheet(store: store, day: day),
  );
}

class DayLogSheet extends StatefulWidget {
  const DayLogSheet({super.key, required this.store, required this.day});
  final CycleStore store;
  final DateTime day;

  @override
  State<DayLogSheet> createState() => _DayLogSheetState();
}

class _DayLogSheetState extends State<DayLogSheet> {
  late final DayLog _log = widget.store.logFor(widget.day);
  late final _note = TextEditingController(text: _log.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    _log.note = _note.text.trim();
    if (!_log.period) _log.flow = null;
    widget.store.setLog(widget.day, _log);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = widget.day;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${monthsLong[d.month - 1]} ${d.day}, ${d.year}',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Period day'),
              secondary: Icon(Icons.water_drop, color: theme.colorScheme.primary),
              value: _log.period,
              onChanged: (v) => setState(() {
                _log.period = v;
                if (v) _log.flow ??= FlowLevel.medium;
              }),
            ),
            if (_log.period) ...[
              Text('Flow', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<FlowLevel>(
                segments: const [
                  ButtonSegment(value: FlowLevel.light, label: Text('Light')),
                  ButtonSegment(value: FlowLevel.medium, label: Text('Medium')),
                  ButtonSegment(value: FlowLevel.heavy, label: Text('Heavy')),
                ],
                selected: {_log.flow ?? FlowLevel.medium},
                onSelectionChanged: (s) => setState(() => _log.flow = s.first),
              ),
              const SizedBox(height: 16),
            ],
            Text('Symptoms', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: allSymptoms.map((s) {
                return FilterChip(
                  label: Text(s),
                  selected: _log.symptoms.contains(s),
                  onSelected: (v) => setState(
                      () => v ? _log.symptoms.add(s) : _log.symptoms.remove(s)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}