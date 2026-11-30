import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/current_focus_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables/matrix_items_table.dart' show Quadrant;
import '../../../data/providers.dart';
import '../../matrix/application/matrix_providers.dart' show matrixMonthProvider;
import '../../matrix/presentation/matrix_screen.dart';
import '../../weekly/application/weekly_providers.dart' show weeklyTodosForWeekProvider;
import '../../weekly/presentation/weekly_screen.dart';
import '../../daily/application/daily_providers.dart' show timeBlocksForDayProvider;
import '../../daily/presentation/daily_planner_screen.dart';
import '../../study_stats/application/study_stats_providers.dart' show subjectsProvider;

/// The flagship "at a glance" screen: today's timeline, this week's to-dos,
/// and this month's Eisenhower matrix, all driven by one shared focus day
/// ([currentFocusDayProvider]) so the three sections always agree on which
/// period they're showing, and each section is directly editable in place
/// rather than being a read-only summary.
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(currentFocusDayProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => ref.read(currentFocusDayProvider.notifier).shiftDays(-1),
            ),
            Text(DateFormat('EEE, MMM d').format(day)),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => ref.read(currentFocusDayProvider.notifier).shiftDays(1),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(currentFocusDayProvider.notifier).set(DateTime.now()),
            child: const Text('Today'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _MatrixGlanceSection(),
          SizedBox(height: 16),
          _WeeklyGlanceSection(),
          SizedBox(height: 16),
          _DailyGlanceSection(),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.onOpen, required this.child});

  final String title;
  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.open_in_full, size: 18),
                  tooltip: 'Open full screen',
                  onPressed: onOpen,
                ),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _MatrixGlanceSection extends ConsumerWidget {
  const _MatrixGlanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ym = ref.watch(currentFocusYearMonthProvider);
    final itemsAsync = ref.watch(matrixMonthProvider((year: ym.year, month: ym.month)));
    final monthLabel = DateFormat.MMMM().format(DateTime(ym.year, ym.month));

    return _SectionCard(
      title: '$monthLabel Matrix',
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const MatrixScreen()),
      ),
      child: itemsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(8),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Text('Failed to load: $error'),
        data: (items) {
          if (items.isEmpty) {
            return const Text('No matrix items yet this month.');
          }
          return Column(
            children: Quadrant.values.map((q) {
              final quadrantItems = items.where((i) => i.quadrant == q).toList();
              if (quadrantItems.isEmpty) return const SizedBox.shrink();
              return _QuadrantGlanceRow(quadrant: q, items: quadrantItems);
            }).toList(),
          );
        },
      ),
    );
  }
}

class _QuadrantGlanceRow extends ConsumerWidget {
  const _QuadrantGlanceRow({required this.quadrant, required this.items});

  final Quadrant quadrant;
  final List<MatrixItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = quadrantColor(quadrant);
    final visible = items.take(3);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(
                quadrantLabel(quadrant),
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text('(${items.length})', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(left: 14, top: 2),
              child: Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: item.done,
                      activeColor: color,
                      onChanged: (value) =>
                          ref.read(matrixRepositoryProvider).setDone(item.id, value ?? false),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        decoration: item.done ? TextDecoration.lineThrough : null,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WeeklyGlanceSection extends ConsumerWidget {
  const _WeeklyGlanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekStart = ref.watch(currentFocusWeekStartProvider);
    final todosAsync = ref.watch(weeklyTodosForWeekProvider(weekStart));
    final weekEnd = endOfWeek(weekStart);
    final label = '${DateFormat('MMM d').format(weekStart)} – ${DateFormat('MMM d').format(weekEnd)}';

    return _SectionCard(
      title: 'This Week ($label)',
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const WeeklyScreen()),
      ),
      child: todosAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(8),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Text('Failed to load: $error'),
        data: (todos) {
          if (todos.isEmpty) {
            return const Text('No to-dos yet for this week.');
          }
          return Column(
            children: todos
                .map(
                  (todo) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: todo.done,
                    onChanged: (value) =>
                        ref.read(weeklyRepositoryProvider).setDone(todo.id, value ?? false),
                    title: Text(
                      todo.title,
                      style: todo.done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _DailyGlanceSection extends ConsumerWidget {
  const _DailyGlanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(currentFocusDayProvider);
    final blocksAsync = ref.watch(timeBlocksForDayProvider(day));
    final subjectsAsync = ref.watch(subjectsProvider);

    return _SectionCard(
      title: 'Today',
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DailyPlannerScreen()),
      ),
      child: blocksAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(8),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Text('Failed to load: $error'),
        data: (blocks) {
          if (blocks.isEmpty) {
            return const Text('No time blocks yet today — open the full planner to drag one in.');
          }
          final subjects = subjectsAsync.asData?.value ?? const <Subject>[];
          final sorted = [...blocks]..sort((a, b) => a.startMinute.compareTo(b.startMinute));
          return Column(
            children: sorted.map((block) {
              final matches = subjects.where((s) => s.id == block.subjectId);
              final subject = matches.isEmpty ? null : matches.first;
              final color = subject != null ? Color(subject.colorArgb) : AppColors.subjectPalette.last;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(
                      '${formatMinutesAsTime(block.startMinute)}–${formatMinutesAsTime(block.endMinute)}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(block.title, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
