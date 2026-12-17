import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/journal_models.dart';
import 'package:lumeno/data/journal_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/data/moods.dart';
import 'package:lumeno/screens/journal_editor_screen.dart';
import 'package:lumeno/widgets/media_widgets.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key, required this.journal});
  final JournalStore journal;

  void _open(BuildContext context, [JournalEntry? entry]) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => JournalEditorScreen(journal: journal, entry: entry)),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = journal.entries;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context),
        icon: const Icon(Icons.edit),
        label: const Text('New entry'),
      ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_book_outlined, size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: 12),
                    Text('Your journal is empty', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'Write, draw, add photos or record a voice memo. It is all private.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: entries.length,
              itemBuilder: (context, i) => _EntryCard(
                entry: entries[i],
                onTap: () => _open(context, entries[i]),
                onDelete: () => _confirmDelete(context, entries[i]),
              ),
            ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, JournalEntry e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await journal.deleteEntry(e);
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onTap, required this.onDelete});
  final JournalEntry entry;
  final VoidCallback onTap, onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = moodById(entry.mood);
    final d = entry.createdAt;
    final time = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final images = entry.attachments
        .where((a) => a.type != AttachmentType.voice)
        .toList();
    final voices = entry.ofType(AttachmentType.voice).length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (mood != null) ...[
                    Text(mood.label,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text('${fmtLong(d)} · $time',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.secondary)),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (_) => onDelete(),
                    itemBuilder: (_) =>
                        const [PopupMenuItem(value: 'delete', child: Text('Delete'))],
                  ),
                ],
              ),
              if (entry.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(entry.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge),
                ),
              if (images.isNotEmpty) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: MediaImage(
                        fileName: images.first.file,
                        width: double.infinity,
                        height: 160),
                  ),
                ),
              ],
              if (images.length > 1 || voices > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (images.length > 1) ...[
                      const Icon(Icons.photo_library_outlined, size: 16),
                      Text(' +${images.length - 1}  '),
                    ],
                    if (voices > 0) ...[
                      const Icon(Icons.mic_none, size: 16),
                      Text(' $voices'),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}