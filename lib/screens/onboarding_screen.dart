import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/services/auth_service.dart';
import 'package:lumeno/widgets/auth_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.store});
  final CycleStore store;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? _gender;

  static const _options = {
    'female': 'Girl / Woman',
    'male': 'Boy / Man',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AuthScaffold(
      subtitle: 'Welcome! Tell us a little about you',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('I am…', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final e in _options.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OptionTile(
                label: e.value,
                selected: _gender == e.key,
                onTap: () => setState(() => _gender = e.key),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _gender == null
                ? null
                : () => widget.store.completeOnboarding(
                      gender: _gender!,
                      cycleTracking: _gender == 'female',
                    ),
            child: const Text('Continue'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: AuthService.signOut, child: const Text('Sign out')),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
        width: selected ? 2 : 1,
      ),
    );
    return Material(
      color: selected ? scheme.primaryContainer : Colors.transparent,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}