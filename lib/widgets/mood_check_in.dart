import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/journal_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/data/moods.dart';
import 'package:lumeno/screens/journal_editor_screen.dart';

class MoodCheckIn extends StatelessWidget {
  const MoodCheckIn({super.key, required this.journal});
  final JournalStore journal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = journal.moodsFor(today());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How are you feeling?', style: theme.textTheme.titleLarge),
            Text('Tap all that apply', style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: moods.map((m) {
                final isOn = selected.contains(m.id);
                return FilterChip(
                  label: Text(m.label),
                  selected: isOn,
                  showCheckmark: false,
                  onSelected: (_) {
                    journal.toggleMood(today(), m.id);
                    if (!isOn) showMoodPrompt(context, journal, m);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showMoodPrompt(BuildContext context, JournalStore journal, Mood m) async {
  if (m.group == MoodGroup.neutral) return;
  final low = m.group == MoodGroup.low;

  final write = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(low ? 'Wanna talk about it?' : "Wanna share what's good today?"),
      content: Text(low
          ? 'Writing it down can make it feel a little lighter.'
          : 'Capture it so you can come back to it later.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Yes'),
        ),
      ],
    ),
  );

  if (write == true && context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalEditorScreen(
          journal: journal,
          mood: m.id,
          prompt: low
              ? "What's on your mind? Let it out, this space is just for you."
              : 'What made today good?',
        ),
      ),
    );
  }
}