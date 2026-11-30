import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/providers.dart';
import '../../../core/widgets/edit_text_dialog.dart';
import '../application/goals_providers.dart';
import 'monthly_goals_screen.dart';

class YearlyGoalsScreen extends ConsumerWidget {
  const YearlyGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(selectedYearProvider);
    final goalsAsync = ref.watch(yearlyGoalsForYearProvider(year));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => ref.read(selectedYearProvider.notifier).set(year - 1),
            ),
            Text('$year Goals'),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => ref.read(selectedYearProvider.notifier).set(year + 1),
            ),
          ],
        ),
      ),
      body: goalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (goals) {
          if (goals.isEmpty) {
            return const Center(
              child: Text('No yearly goals yet.\nTap + to set your first one.',
                  textAlign: TextAlign.center),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final goal = goals[i];
              return Card(
                child: ListTile(
                  title: Text(goal.title),
                  subtitle: goal.description != null ? Text(goal.description!) : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        ref.read(goalsRepositoryProvider).deleteYearlyGoal(goal.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MonthlyGoalsScreen(yearlyGoal: goal),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await showEditTextDialog(
            context,
            dialogTitle: 'New yearly goal',
            withDescription: true,
          );
          if (result == null) return;
          await ref.read(goalsRepositoryProvider).createYearlyGoal(
                year: year,
                title: result.title,
                description: result.description,
              );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
