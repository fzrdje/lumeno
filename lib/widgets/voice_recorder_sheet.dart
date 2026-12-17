import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import 'package:lumeno/services/media_service.dart';

Future<String?> showVoiceRecorder(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => const VoiceRecorderSheet(),
  );
}

class VoiceRecorderSheet extends StatefulWidget {
  const VoiceRecorderSheet({super.key});

  @override
  State<VoiceRecorderSheet> createState() => _VoiceRecorderSheetState();
}

class _VoiceRecorderSheetState extends State<VoiceRecorderSheet> {
  final _recorder = AudioRecorder();
  Timer? _timer;
  int _seconds = 0;
  bool _recording = false;
  String? _name;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await _recorder.hasPermission()) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Lumeno needs microphone access to record voice memos.')));
      if (mounted) Navigator.pop(context);
      return;
    }
    _name = MediaService.newName('m4a');
    final f = await MediaService.file(_name!);
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: f.path);
    if (!mounted) return;
    setState(() => _recording = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _seconds++));
  }

  Future<void> _finish({required bool keep}) async {
    _timer?.cancel();
    if (_recording) await _recorder.stop();
    if (!keep && _name != null) await MediaService.delete(_name!);
    if (mounted) Navigator.pop(context, keep ? _name : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mic, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(_recording ? 'Recording…' : 'Starting…', style: theme.textTheme.titleMedium),
            Text(time, style: theme.textTheme.displaySmall),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _finish(keep: false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _recording ? () => _finish(keep: true) : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('Done'),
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