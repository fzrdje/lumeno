import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/journal_models.dart';
import 'package:lumeno/data/journal_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/data/moods.dart';
import 'package:lumeno/screens/drawing_screen.dart';
import 'package:lumeno/services/media_service.dart';
import 'package:lumeno/widgets/media_widgets.dart';
import 'package:lumeno/widgets/voice_recorder_sheet.dart';

class JournalEditorScreen extends StatefulWidget {
  const JournalEditorScreen({
    super.key,
    required this.journal,
    this.entry,
    this.mood,
    this.prompt,
  });

  final JournalStore journal;
  final JournalEntry? entry;
  final String? mood;
  final String? prompt;

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  late final JournalEntry _entry = widget.entry?.copy() ??
      JournalEntry(
        id: widget.journal.newId(),
        createdAt: DateTime.now(),
        mood: widget.mood,
        prompt: widget.prompt,
      );
  late final _text = TextEditingController(text: _entry.text);
  final _picker = ImagePicker();
  final _added = <String>[];
  final _removed = <String>[];
  bool _dirty = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _attach(Attachment a) {
    if (!mounted) return;
    setState(() {
      _entry.attachments.add(a);
      _added.add(a.file);
      _dirty = true;
    });
  }

  void _remove(Attachment a) {
    setState(() {
      _entry.attachments.remove(a);
      _dirty = true;
      if (_added.remove(a.file)) {
        MediaService.delete(a.file);
      } else {
        _removed.add(a.file);
      }
    });
  }

  Future<void> _addPhoto(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 2000);
    if (x == null) return;
    final name = await MediaService.importFile(x.path, 'jpg');
    _attach(Attachment(AttachmentType.photo, name));
  }

  Future<void> _addVoice() async {
    final name = await showVoiceRecorder(context);
    if (name != null) _attach(Attachment(AttachmentType.voice, name));
  }

  Future<void> _addDrawing() async {
    final bytes = await Navigator.push<Uint8List>(
        context, MaterialPageRoute(builder: (_) => const DrawingScreen()));
    if (bytes == null) return;
    final name = await MediaService.saveBytes(bytes, 'png');
    _attach(Attachment(AttachmentType.drawing, name));
  }

  void _save() {
    _entry.text = _text.text.trim();
    if (_entry.text.isEmpty && _entry.attachments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Write something, or add a photo, voice memo or drawing.')));
      return;
    }
    widget.journal.saveEntry(_entry);
    for (final f in _removed) {
      MediaService.delete(f);
    }
    Navigator.pop(context);
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text("What you wrote or added won't be saved."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Discard')),
        ],
      ),
    );
    if (leave != true) return;
    for (final f in _added) {
      await MediaService.delete(f);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = moodById(_entry.mood);
    final images = _entry.attachments.where((a) => a.type != AttachmentType.voice).toList();
    final voices = _entry.ofType(AttachmentType.voice).toList();

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry == null ? 'New entry' : 'Edit entry'),
          actions: [TextButton(onPressed: _save, child: const Text('Save'))],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          children: [
            Text(fmtLong(_entry.createdAt),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary)),
            if (mood != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text('Feeling ${mood.label.toLowerCase()}'),
                ),
              ),
            ],
            TextField(
              controller: _text,
              autofocus: widget.entry == null,
              minLines: 8,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => _markDirty(),
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: _entry.prompt ?? 'Write anything…',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            if (images.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in images)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: MediaImage(
                              key: ValueKey(a.file), fileName: a.file, width: 104, height: 104),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _remove(a),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            for (final a in voices)
              VoiceTile(key: ValueKey(a.file), fileName: a.file, onDelete: () => _remove(a)),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  tooltip: 'Photo',
                  icon: const Icon(Icons.photo_library_outlined),
                  onPressed: () => _addPhoto(ImageSource.gallery),
                ),
                IconButton(
                  tooltip: 'Camera',
                  icon: const Icon(Icons.photo_camera_outlined),
                  onPressed: () => _addPhoto(ImageSource.camera),
                ),
                IconButton(
                  tooltip: 'Voice memo',
                  icon: const Icon(Icons.mic_none),
                  onPressed: _addVoice,
                ),
                IconButton(
                  tooltip: 'Draw',
                  icon: const Icon(Icons.brush_outlined),
                  onPressed: _addDrawing,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}