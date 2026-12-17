import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/services/auth_service.dart';
import 'package:lumeno/widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.store});
  final CycleStore store;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.store.name);
  late final _bio = TextEditingController(text: widget.store.bio);
  late DateTime? _birthday = widget.store.birthday;
  late String _theme = widget.store.theme;
  late String? _avatarB64 = widget.store.avatarBase64;
  late Uint8List? _avatarBytes = widget.store.avatar;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _pickPhoto(ImageSource source) async {
    final x = await ImagePicker().pickImage(
      source: source,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 70,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (bytes.length > 400000) {
      _snack('That photo is too large. Please try another one.');
      return;
    }
    setState(() {
      _avatarBytes = bytes;
      _avatarB64 = base64Encode(bytes);
    });
  }

  void _photoOptions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(c);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(c);
                _pickPhoto(ImageSource.camera);
              },
            ),
            if (_avatarBytes != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove photo'),
                onTap: () {
                  Navigator.pop(c);
                  setState(() {
                    _avatarBytes = null;
                    _avatarB64 = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(2005, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _birthday = dayOnly(picked));
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      _snack('Please enter your name.');
      return;
    }
    widget.store.updateProfile(
      name: name,
      bio: _bio.text.trim(),
      birthday: _birthday,
      theme: _theme,
      avatarBase64: _avatarB64,
    );
    AuthService.currentUser?.updateDisplayName(name);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = _birthday;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: GestureDetector(
              onTap: _photoOptions,
              child: Stack(
                children: [
                  UserAvatar(name: _name.text, bytes: _avatarBytes, radius: 56),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: theme.colorScheme.primary,
                      child: Icon(Icons.edit, size: 18, color: theme.colorScheme.onPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: TextButton(onPressed: _photoOptions, child: const Text('Change photo')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
                labelText: 'Name', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bio,
            maxLength: 80,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'About me',
              hintText: 'A few words about you',
              prefixIcon: Icon(Icons.format_quote_outlined),
            ),
          ),
          const SizedBox(height: 4),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cake_outlined),
              title: const Text('Birthday'),
              subtitle: Text(b == null
                  ? 'Not set'
                  : '${monthsLong[b.month - 1]} ${b.day}, ${b.year}'),
              trailing: b == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _birthday = null),
                    ),
              onTap: _pickBirthday,
            ),
          ),
          const SizedBox(height: 20),
          Text('Theme', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                  value: 'system', label: Text('System'), icon: Icon(Icons.brightness_auto)),
              ButtonSegment(
                  value: 'light', label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
              ButtonSegment(
                  value: 'dark', label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
            ],
            selected: {_theme},
            onSelectionChanged: (s) => setState(() => _theme = s.first),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}