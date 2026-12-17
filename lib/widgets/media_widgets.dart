import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lumeno/services/media_service.dart';

class MediaImage extends StatefulWidget {
  const MediaImage({super.key, required this.fileName, this.width, this.height});
  final String fileName;
  final double? width, height;

  @override
  State<MediaImage> createState() => _MediaImageState();
}

class _MediaImageState extends State<MediaImage> {
  late final Future<File> _file = MediaService.file(widget.fileName);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<File>(
      future: _file,
      builder: (context, snap) {
        final f = snap.data;
        if (f == null) return SizedBox(width: widget.width, height: widget.height);
        if (!f.existsSync()) {
          return Container(
            width: widget.width,
            height: widget.height,
            color: scheme.primaryContainer,
            alignment: Alignment.center,
            child: Icon(Icons.image_not_supported_outlined,
                color: scheme.onPrimaryContainer),
          );
        }
        return Image.file(f, width: widget.width, height: widget.height, fit: BoxFit.cover);
      },
    );
  }
}

class VoiceTile extends StatefulWidget {
  const VoiceTile({super.key, required this.fileName, this.onDelete});
  final String fileName;
  final VoidCallback? onDelete;

  @override
  State<VoiceTile> createState() => _VoiceTileState();
}

class _VoiceTileState extends State<VoiceTile> {
  final _player = AudioPlayer();
  bool _ready = false;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final f = await MediaService.file(widget.fileName);
    if (!await f.exists()) {
      if (mounted) setState(() => _missing = true);
      return;
    }
    await _player.setFilePath(f.path);
    if (mounted) setState(() => _ready = true);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration? d) {
    if (d == null) return '0:00';
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: StreamBuilder<PlayerState>(
          stream: _player.playerStateStream,
          builder: (context, snap) {
            final state = snap.data;
            final completed = state?.processingState == ProcessingState.completed;
            final playing = (state?.playing ?? false) && !completed;
            return IconButton.filledTonal(
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              onPressed: !_ready
                  ? null
                  : () async {
                      if (playing) {
                        await _player.pause();
                      } else {
                        if (completed) await _player.seek(Duration.zero);
                        _player.play();
                      }
                    },
            );
          },
        ),
        title: Text(_missing ? 'Voice memo (saved on another phone)' : 'Voice memo'),
        subtitle: _missing
            ? null
            : StreamBuilder<Duration>(
                stream: _player.positionStream,
                builder: (context, snap) =>
                    Text('${_fmt(snap.data)} / ${_fmt(_player.duration)}'),
              ),
        trailing: widget.onDelete == null
            ? null
            : IconButton(icon: const Icon(Icons.close), onPressed: widget.onDelete),
      ),
    );
  }
}