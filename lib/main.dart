import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/goals/presentation/yearly_goals_screen.dart';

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
      home: const YearlyGoalsScreen(),
    );
  }
}
