import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables/matrix_items_table.dart' show Quadrant;
import '../../../data/providers.dart';
import '../application/matrix_providers.dart';

String quadrantLabel(Quadrant quadrant) => switch (quadrant) {
      Quadrant.doNow => 'Do Now',
      Quadrant.schedule => 'Schedule',
      Quadrant.delegate => 'Delegate',
      Quadrant.eliminate => 'Eliminate',
    };

Color quadrantColor(Quadrant quadrant) => switch (quadrant) {
      Quadrant.doNow => AppColors.quadrantDoNow,
      Quadrant.schedule => AppColors.quadrantSchedule,
      Quadrant.delegate => AppColors.quadrantDelegate,
      Quadrant.eliminate => AppColors.quadrantEliminate,
    };

class MatrixScreen extends ConsumerWidget {
  const MatrixScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(selectedMatrixYearProvider);
    final month = ref.watch(selectedMatrixMonthProvider);
    final itemsAsync = ref.watch(matrixMonthProvider((year: year, month: month)));

    return Scaffold(
      appBar: AppBar(title: const Text('Eisenhower Matrix')),
      body: Column(
        children: [
          _MonthSelector(year: year, month: month),
          Expanded(
            child: itemsAsync.when(
              data: (items) => _MatrixGrid(items: items, year: year, month: month),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Failed to load: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createItem(context, ref, year, month),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _createItem(BuildContext context, WidgetRef ref, int year, int month) async {
    final result = await showMatrixItemDialog(context);
    if (result == null) return;
    await ref.read(matrixRepositoryProvider).create(
          year: year,
          month: month,
          title: result.title,
          quadrant: result.quadrant,
        );
  }
}

class _MonthSelector extends ConsumerWidget {
  const _MonthSelector({required this.year, required this.month});

  final int year;
  final int month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void shift(int delta) {
      var newMonth = month + delta;
      var newYear = year;
      if (newMonth > 12) {
        newMonth = 1;
        newYear++;
      } else if (newMonth < 1) {
        newMonth = 12;
        newYear--;
      }
      ref.read(selectedMatrixYearProvider.notifier).set(newYear);
      ref.read(selectedMatrixMonthProvider.notifier).set(newMonth);
    }

    final label = DateFormat.MMMM().format(DateTime(year, month));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => shift(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            '$label $year',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          IconButton(
            onPressed: () => shift(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _MatrixGrid extends StatelessWidget {
  const _MatrixGrid({required this.items, required this.year, required this.month});

  final List<MatrixItem> items;
  final int year;
  final int month;

  List<MatrixItem> _forQuadrant(Quadrant quadrant) =>
      items.where((item) => item.quadrant == quadrant).toList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _QuadrantCell(quadrant: Quadrant.doNow, items: _forQuadrant(Quadrant.doNow))),
                const SizedBox(width: 8),
                Expanded(child: _QuadrantCell(quadrant: Quadrant.schedule, items: _forQuadrant(Quadrant.schedule))),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _QuadrantCell(quadrant: Quadrant.delegate, items: _forQuadrant(Quadrant.delegate))),
                const SizedBox(width: 8),
                Expanded(child: _QuadrantCell(quadrant: Quadrant.eliminate, items: _forQuadrant(Quadrant.eliminate))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuadrantCell extends ConsumerWidget {
  const _QuadrantCell({required this.quadrant, required this.items});

  final Quadrant quadrant;
  final List<MatrixItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = quadrantColor(quadrant);

    return DragTarget<MatrixItem>(
      onWillAcceptWithDetails: (details) => details.data.quadrant != quadrant,
      onAcceptWithDetails: (details) {
        ref.read(matrixRepositoryProvider).setQuadrant(details.data.id, quadrant);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return Card(
          key: Key('quadrant-${quadrant.name}'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: color.withValues(alpha: isHovering ? 0.9 : 0.4), width: isHovering ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      quadrantLabel(quadrant),
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: color, fontWeight: FontWeight.w700),
                    ),
                    Text('${items.length}', style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('No items', style: TextStyle(fontSize: 12)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) => _MatrixItemCard(item: items[index], accent: color),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MatrixItemCard extends ConsumerWidget {
  const _MatrixItemCard({required this.item, required this.accent});

  final MatrixItem item;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = _ItemRow(item: item, accent: accent);

    return LongPressDraggable<MatrixItem>(
      data: item,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(width: 160, child: _ItemRow(item: item, accent: accent, isFeedback: true)),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: child),
      child: child,
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item, required this.accent, this.isFeedback = false});

  final MatrixItem item;
  final Color accent;
  final bool isFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: isFeedback ? 4 : 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          children: [
            Checkbox(
              value: item.done,
              activeColor: accent,
              onChanged: isFeedback ? null : (value) => ref.read(matrixRepositoryProvider).setDone(item.id, value ?? false),
            ),
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  decoration: item.done ? TextDecoration.lineThrough : null,
                  color: item.done ? Theme.of(context).colorScheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (!isFeedback)
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => ref.read(matrixRepositoryProvider).delete(item.id),
              ),
          ],
        ),
      ),
    );
  }
}

class MatrixItemDialogResult {
  const MatrixItemDialogResult({required this.title, required this.quadrant});

  final String title;
  final Quadrant quadrant;
}

/// A minimal create/quadrant-picker dialog.
///
/// The brief for this feature expected a reusable `showEditTextDialog` in
/// `lib/core/widgets/edit_text_dialog.dart` to already exist. That file does
/// not exist anywhere in this repo yet, so this is a small local dialog
/// scoped to the matrix feature. Swap this out for the shared dialog (with a
/// quadrant picker bolted on) once it lands.
Future<MatrixItemDialogResult?> showMatrixItemDialog(BuildContext context) {
  final controller = TextEditingController();
  var selected = Quadrant.doNow;

  return showDialog<MatrixItemDialogResult>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('New matrix item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Title'),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            SegmentedButton<Quadrant>(
              segments: Quadrant.values
                  .map((q) => ButtonSegment(value: q, label: Text(quadrantLabel(q))))
                  .toList(),
              selected: {selected},
              onSelectionChanged: (selection) => setState(() => selected = selection.first),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = controller.text.trim();
              if (title.isEmpty) return;
              Navigator.of(context).pop(MatrixItemDialogResult(title: title, quadrant: selected));
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}
