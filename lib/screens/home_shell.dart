import 'package:material_ui/material_ui.dart';

import 'package:lumeno/data/cycle_store.dart';
import 'package:lumeno/data/journal_store.dart';
import 'package:lumeno/screens/calendar_screen.dart';
import 'package:lumeno/screens/insights_screen.dart';
import 'package:lumeno/screens/journal_screen.dart';
import 'package:lumeno/screens/onboarding_screen.dart';
import 'package:lumeno/screens/profile_screen.dart';
import 'package:lumeno/screens/today_screen.dart';

class _TabInfo {
  const _TabInfo(this.label, this.title, this.icon, this.selectedIcon, this.builder);
  final String label, title;
  final IconData icon, selectedIcon;
  final Widget Function() builder;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.uid});
  final String uid;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final CycleStore _store = CycleStore(widget.uid);
  late final JournalStore _journal = JournalStore(widget.uid);
  String _current = 'Today';

  @override
  void dispose() {
    _store.dispose();
    _journal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, _journal]),
      builder: (context, _) {
        if (!_store.loaded || !_journal.loaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!_store.onboarded) return OnboardingScreen(store: _store);

        final tabs = <_TabInfo>[
          _TabInfo('Today', 'Lumeno', Icons.auto_awesome_outlined, Icons.auto_awesome,
              () => TodayScreen(store: _store, journal: _journal)),
          if (_store.cycleTracking)
            _TabInfo('Calendar', 'Calendar', Icons.calendar_month_outlined,
                Icons.calendar_month, () => CalendarScreen(store: _store)),
          _TabInfo('Journal', 'Journal', Icons.menu_book_outlined, Icons.menu_book,
              () => JournalScreen(journal: _journal)),
          if (_store.cycleTracking)
            _TabInfo('Insights', 'Insights', Icons.insights_outlined, Icons.insights,
                () => InsightsScreen(store: _store)),
          _TabInfo('Me', 'Me', Icons.person_outline, Icons.person,
              () => ProfileScreen(store: _store)),
        ];

        var index = tabs.indexWhere((t) => t.label == _current);
        if (index < 0) index = 0;
        final tab = tabs[index];

        return Scaffold(
          appBar: AppBar(title: Text(tab.title)),
          body: tab.builder(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => _current = tabs[i].label),
            destinations: [
              for (final t in tabs)
                NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selectedIcon),
                  label: t.label,
                ),
            ],
          ),
        );
      },
    );
  }
}