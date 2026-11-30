import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../core/widgets/edit_text_dialog.dart';
import '../application/goals_providers.dart';

/// Monthly goals rolled up under a single yearly goal.
class MonthlyGoalsScreen extends ConsumerWidget {
  const MonthlyGoalsScreen({super.key, required this.yearlyGoal});

  final YearlyGoal yearlyGoal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(monthlyGoalsForYearlyGoalProvider(yearlyGoal.id));

    return Scaffold(
      appBar: AppBar(title: Text(yearlyGoal.title)),
      body: goalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (monthlyGoals) {
          if (monthlyGoals.isEmpty) {
            return const Center(
              child: Text('No monthly goals yet. Tap + to break this down by month.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: monthlyGoals.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final goal = monthlyGoals[i];
              return Card(
                child: ListTile(
                  title: Text(goal.title),
                  subtitle: Text('${goal.year}.${goal.month.toString().padLeft(2, '0')}'
                      '${goal.description != null ? '\n${goal.description}' : ''}'),
                  isThreeLine: goal.description != null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        ref.read(goalsRepositoryProvider).deleteMonthlyGoal(goal.id),
                  ),
                  onTap: () async {
                    final result = await showEditTextDialog(
                      context,
                      dialogTitle: 'Edit monthly goal',
                      initialTitle: goal.title,
                      initialDescription: goal.description,
                      withDescription: true,
                    );
                    if (result == null) return;
                    await ref.read(goalsRepositoryProvider).updateMonthlyGoal(
                          goal.copyWith(
                            title: result.title,
                            description: Value(result.description),
                          ),
                        );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final now = DateTime.now();
          final result = await showEditTextDialog(
            context,
            dialogTitle: 'New monthly goal',
            withDescription: true,
          );
          if (result == null) return;
          await ref.read(goalsRepositoryProvider).createMonthlyGoal(
                yearlyGoalId: yearlyGoal.id,
                year: now.year,
                month: now.month,
                title: result.title,
                description: result.description,
              );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
