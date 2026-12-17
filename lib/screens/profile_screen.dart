import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/screens/edit_profile_screen.dart';
import 'package:lumeno/services/auth_service.dart';
import 'package:lumeno/widgets/user_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.store});
  final CycleStore store;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _dragCycle;
  int? _dragPeriod;

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  void _editProfile() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EditProfileScreen(store: widget.store)),
      );

  Future<void> _deleteAccount() async {
    final usesPassword = AuthService.usesPassword;
    final pass = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete your account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'This permanently deletes your account and all your data. It cannot be undone.'),
            const SizedBox(height: 16),
            if (usesPassword)
              TextField(
                controller: pass,
                obscureText: true,
                autofocus: true,
                decoration:
                    const InputDecoration(labelText: 'Enter your password to confirm'),
              )
            else
              const Text("You'll be asked to confirm with your Google account."),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;

    final password = pass.text;
    if (usesPassword && password.isEmpty) {
      _snack('Please enter your password.');
      return;
    }

    try {
      await AuthService.deleteAccount(password: usesPassword ? password : null);
    } catch (e) {
      if (mounted) _snack(AuthService.messageFor(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final user = AuthService.currentUser;
    final cycle = _dragCycle ?? store.defaultCycle;
    final period = _dragPeriod ?? store.defaultPeriod;
    final name = store.name.isNotEmpty ? store.name : (user?.displayName ?? '');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _editProfile,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  UserAvatar(name: name, bytes: store.avatar, radius: 34),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name.isEmpty ? 'Your name' : name,
                            style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 2),
                        Text(
                          store.bio.isNotEmpty ? store.bio : (user?.email ?? ''),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.colorScheme.secondary),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_outlined),
                ],
              ),
            ),
          ),
        ),
        if (user != null && !user.emailVerified && user.email != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.mark_email_unread_outlined),
              title: const Text('Please verify your email'),
              subtitle: const Text('Check your inbox for the link.'),
              trailing: TextButton(
                onPressed: () async {
                  await AuthService.resendVerification();
                  if (mounted) _snack('Verification email sent.');
                },
                child: const Text('Resend'),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            secondary: Icon(Icons.water_drop_outlined, color: theme.colorScheme.primary),
            title: const Text('Track my menstrual cycle'),
            subtitle: const Text('Shows the calendar, predictions and insights'),
            value: store.cycleTracking,
            onChanged: store.setCycleTracking,
          ),
        ),
        if (store.cycleTracking) ...[
          const SizedBox(height: 16),
          Text('Cycle settings', style: theme.textTheme.titleLarge),
          Text('Used until Lumeno has learned your own averages.',
              style: theme.textTheme.bodySmall),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  ListTile(title: const Text('Cycle length'), trailing: Text('$cycle days')),
                  Slider(
                    min: 21,
                    max: 40,
                    divisions: 19,
                    value: cycle.toDouble(),
                    label: '$cycle',
                    onChanged: (v) => setState(() => _dragCycle = v.round()),
                    onChangeEnd: (v) {
                      store.setDefaults(cycle: v.round());
                      setState(() => _dragCycle = null);
                    },
                  ),
                  ListTile(title: const Text('Period length'), trailing: Text('$period days')),
                  Slider(
                    min: 2,
                    max: 10,
                    divisions: 8,
                    value: period.toDouble(),
                    label: '$period',
                    onChanged: (v) => setState(() => _dragPeriod = v.round()),
                    onChangeEnd: (v) {
                      store.setDefaults(period: v.round());
                      setState(() => _dragPeriod = null);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                onTap: AuthService.signOut,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.delete_forever, color: theme.colorScheme.error),
                title: Text('Delete account',
                    style: TextStyle(color: theme.colorScheme.error)),
                subtitle: const Text('Removes your account and all your data'),
                onTap: _deleteAccount,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
