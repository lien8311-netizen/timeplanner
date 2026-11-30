import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/overview/presentation/overview_screen.dart';
import 'features/goals/presentation/yearly_goals_screen.dart';
import 'features/study_stats/presentation/study_stats_screen.dart';
import 'features/study_stats/presentation/subjects_screen.dart';

void main() {
  runApp(const ProviderScope(child: TimePlannerApp()));
}

class TimePlannerApp extends StatelessWidget {
  const TimePlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimePlanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const RootShell(),
    );
  }
}

/// Bottom-nav shell: Overview is the flagship at-a-glance-and-edit home
/// screen; Goals and Study Stats are the two other top-level destinations.
/// The monthly matrix / weekly to-do / daily planner screens are reached
/// from Overview's section headers rather than getting their own bottom-nav
/// slots, keeping the primary navigation minimal.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    OverviewScreen(),
    YearlyGoalsScreen(),
    StudyStatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
          const NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Goals'),
          const NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Stats'),
        ],
      ),
      floatingActionButton: _index == 2
          ? FloatingActionButton.small(
              heroTag: 'subjects',
              tooltip: 'Manage subjects',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SubjectsScreen()),
              ),
              child: const Icon(Icons.label_outline),
            )
          : null,
    );
  }
}
