import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.bytes, this.radius = 28});
  final String name;
  final Uint8List? bytes;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      backgroundImage: bytes != null ? MemoryImage(bytes!) : null,
      child: bytes == null
          ? Text(initial,
              style: TextStyle(fontSize: radius * 0.8, color: scheme.onPrimaryContainer))
          : null,
    );
  }
}