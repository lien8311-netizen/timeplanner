import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/providers.dart';
import '../application/weekly_providers.dart';

class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key});

  static const _pullFromMatrixTooltip = "Pull from this month's matrix";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekStart = ref.watch(selectedWeekProvider);
    final weekEnd = endOfWeek(weekStart);
    final todosAsync = ref.watch(weeklyTodosForWeekProvider(weekStart));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => ref
                  .read(selectedWeekProvider.notifier)
                  .set(weekStart.subtract(const Duration(days: 7))),
            ),
            Text(_formatWeekRange(weekStart, weekEnd)),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => ref
                  .read(selectedWeekProvider.notifier)
                  .set(weekStart.add(const Duration(days: 7))),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _pullFromMatrixTooltip,
            icon: const Icon(Icons.move_to_inbox_outlined),
            onPressed: () => _pullFromMatrix(ref, weekStart),
          ),
        ],
      ),
      body: todosAsync.when(
        data: (todos) {
          if (todos.isEmpty) {
            return Center(
              child: Text(
                'No to-dos yet for this week.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: todos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final todo = todos[index];
              return Card(
                child: ListTile(
                  leading: Checkbox(
                    value: todo.done,
                    onChanged: (value) =>
                        ref.read(weeklyRepositoryProvider).setDone(todo.id, value ?? false),
                  ),
                  title: Text(
                    todo.title,
                    style: todo.done
                        ? const TextStyle(decoration: TextDecoration.lineThrough)
                        : null,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref.read(weeklyRepositoryProvider).delete(todo.id),
                  ),
                ),
              );
            },
          );
        },
        error: (error, stack) => Center(child: Text('Error: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addManualTodo(context, ref, weekStart),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _pullFromMatrix(WidgetRef ref, DateTime weekStart) async {
    final items = await ref
        .read(matrixRepositoryProvider)
        .watchMonth(weekStart.year, weekStart.month)
        .first;
    await ref.read(weeklyRepositoryProvider).populateFromMatrix(weekStart, items);
  }

  Future<void> _addManualTodo(BuildContext context, WidgetRef ref, DateTime weekStart) async {
    final title = await _showAddTodoDialog(context);
    if (title == null || title.trim().isEmpty) return;
    await ref.read(weeklyRepositoryProvider).createManual(weekStart, title.trim());
  }

  String _formatWeekRange(DateTime start, DateTime end) {
    final startStr = DateFormat('MMM d').format(start);
    final endStr = DateFormat('MMM d').format(end);
    return '$startStr – $endStr';
  }
}

/// Local stand-in for the shared showEditTextDialog helper: that widget
/// (lib/core/widgets/edit_text_dialog.dart) isn't present in this worktree
/// yet, and this feature is scoped to lib/features/weekly/** only.
Future<String?> _showAddTodoDialog(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add to-do'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Title'),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text),
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
