// WHY hand-rolled instead of the `kalender` package: kalender's drag-target
// machinery (VerticalDragTarget / DragTargetUtilities.handleDragDetails, see
// the installed kalender 0.22.0 source under
// lib/src/widgets/drag_targets/vertical_drag_target.dart) only recognizes
// its own internal Create/Resize/Reschedule payloads wrapping a
// CalendarEvent — an external drag payload (a WeeklyTodo dragged in from the
// side panel) is rejected as "unknown data type" before any of our callbacks
// would fire. Its event model also requires subclassing CalendarEvent with
// UTC-stored start/end and auto-generated String ids, which doesn't map
// cleanly onto the existing int-keyed TimeBlock rows, and this package
// version ships no example/lib to adapt from. That's exactly the
// "drop an external to-do" friction flagged as a fallback trigger, so this
// screen instead uses a SingleChildScrollView + Stack of Positioned
// TimeBlock cards over an hour-gridline background, with a single
// DragTarget<Object> handling both the weekly-todo-drop-to-create and
// existing-block-move interactions, per the hand-rolled approach.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../calendar_sync/application/google_auth_controller.dart';
import '../../calendar_sync/application/google_calendar_providers.dart';
import '../../calendar_sync/domain/google_calendar_event.dart';
import '../../calendar_sync/presentation/google_account_sheet.dart';
import '../application/daily_providers.dart';

const double _hourHeight = 60.0;
const double _minuteHeight = _hourHeight / 60;
const double _labelWidth = 48.0;
const double _totalHeight = _hourHeight * 24;
const int _minutesPerDay = 24 * 60;
const int _defaultDurationMinutes = 60;

int _clampInt(int value, int min, int max) => value < min ? min : (value > max ? max : value);

int _snapMinutesTo15(double rawMinutes) {
  final snapped = (rawMinutes / 15).round() * 15;
  return _clampInt(snapped, 0, _minutesPerDay);
}

/// Minimal inline title-entry dialog. Not shared via lib/core/widgets since
/// this feature is scoped to lib/features/daily/** only.
Future<String?> _showTitleDialog(BuildContext context, {required String dialogTitle}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(dialogTitle),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Title')),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final title = controller.text.trim();
            if (title.isEmpty) return;
            Navigator.of(context).pop(title);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// Wrapper so a single `DragTarget<Object>` can distinguish "moving an
/// existing block" from "dropping a weekly to-do to create one" by type.
class _DraggedBlock {
  const _DraggedBlock(this.block);
  final TimeBlock block;
}

class DailyPlannerScreen extends ConsumerWidget {
  const DailyPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDay = ref.watch(selectedDayProvider);
    final blocksAsync = ref.watch(timeBlocksForDayProvider(selectedDay));
    final weekStart = startOfWeek(selectedDay);
    final todosAsync = ref.watch(weeklyTodosForWeekProvider(weekStart));
    final googleAuth = ref.watch(googleAuthControllerProvider);
    final googleDay = googleAuth.authorized
        ? ref.watch(googleCalendarDayProvider(selectedDay)).asData?.value
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => ref
              .read(selectedDayProvider.notifier)
              .set(selectedDay.subtract(const Duration(days: 1))),
        ),
        title: Text(DateFormat('EEE, MMM d').format(selectedDay)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(googleAuth.authorized ? Icons.cloud_done : Icons.cloud_outlined),
            tooltip: 'Google Calendar',
            onPressed: () => showGoogleAccountSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => ref
                .read(selectedDayProvider.notifier)
                .set(selectedDay.add(const Duration(days: 1))),
          ),
        ],
      ),
      body: Column(
        children: [
          if (googleDay != null && googleDay.allDayTitles.isNotEmpty)
            _AllDayEventsBanner(titles: googleDay.allDayTitles),
          Expanded(
            child: blocksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (blocks) => _DayGrid(
                day: selectedDay,
                blocks: blocks,
                googleEvents: googleDay?.timed ?? const [],
              ),
            ),
          ),
          _WeeklyTodoPanel(todosAsync: todosAsync),
        ],
      ),
    );
  }
}

class _AllDayEventsBanner extends StatelessWidget {
  const _AllDayEventsBanner({required this.titles});

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: scheme.secondaryContainer,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final title in titles)
            Chip(
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.event, size: 14),
              label: Text(title, style: const TextStyle(fontSize: 11)),
            ),
        ],
      ),
    );
  }
}

class _DayGrid extends ConsumerStatefulWidget {
  const _DayGrid({required this.day, required this.blocks, this.googleEvents = const []});

  final DateTime day;
  final List<TimeBlock> blocks;
  final List<GoogleCalendarEvent> googleEvents;

  @override
  ConsumerState<_DayGrid> createState() => _DayGridState();
}

class _DayGridState extends ConsumerState<_DayGrid> {
  final _gridKey = GlobalKey();

  int _minuteAtGlobalOffset(Offset globalOffset) {
    final box = _gridKey.currentContext!.findRenderObject() as RenderBox;
    final local = box.globalToLocal(globalOffset);
    return _snapMinutesTo15(local.dy / _minuteHeight);
  }

  Future<void> _createFreeformAt(int rawStartMinute) async {
    // A tap within the last 7 minutes of the day snaps to exactly
    // _minutesPerDay (midnight); without this clamp the block below would
    // get start == end == _minutesPerDay, a zero-duration block that's
    // invisible and impossible to interact with. Leave at least 15 minutes
    // of room, mirroring the minimum block length enforced by resize.
    final startMinute = _clampInt(rawStartMinute, 0, _minutesPerDay - 15);
    final title = await _showTitleDialog(context, dialogTitle: 'New time block');
    if (title == null) return;
    final endMinute = _clampInt(startMinute + _defaultDurationMinutes, startMinute + 15, _minutesPerDay);
    await ref.read(dailyRepositoryProvider).createFreeform(
          day: widget.day,
          startMinute: startMinute,
          endMinute: endMinute,
          title: title,
        );
  }

  void _handleAccept(DragTargetDetails<Object> details) {
    final startMinute = _minuteAtGlobalOffset(details.offset);
    final data = details.data;
    final repo = ref.read(dailyRepositoryProvider);
    if (data is WeeklyTodo) {
      final clampedStart = _clampInt(startMinute, 0, _minutesPerDay - _defaultDurationMinutes);
      repo.createFromWeeklyTodo(
        weeklyTodo: data,
        day: widget.day,
        startMinute: clampedStart,
        endMinute: clampedStart + _defaultDurationMinutes,
      );
    } else if (data is _DraggedBlock) {
      final duration = data.block.endMinute - data.block.startMinute;
      final clampedStart = _clampInt(startMinute, 0, _minutesPerDay - duration);
      repo.reschedule(data.block.id, startMinute: clampedStart, endMinute: clampedStart + duration);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        key: _gridKey,
        height: _totalHeight,
        child: DragTarget<Object>(
          onWillAcceptWithDetails: (details) =>
              details.data is WeeklyTodo || details.data is _DraggedBlock,
          onAcceptWithDetails: _handleAccept,
          builder: (context, candidateData, rejectedData) {
            return Stack(
              children: [
                const Positioned.fill(child: _HourLines()),
                Positioned.fill(
                  left: _labelWidth,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) =>
                        _createFreeformAt(_snapMinutesTo15(details.localPosition.dy / _minuteHeight)),
                  ),
                ),
                for (final event in widget.googleEvents)
                  _GoogleEventTile(key: ValueKey('google-${event.id}'), event: event),
                for (final block in widget.blocks)
                  _TimeBlockTile(key: ValueKey(block.id), block: block),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HourLines extends StatelessWidget {
  const _HourLines();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (var hour = 0; hour < 24; hour++)
          Container(
            height: _hourHeight,
            decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outlineVariant))),
            child: Padding(
              padding: const EdgeInsets.only(left: 4, top: 2),
              child: SizedBox(
                width: _labelWidth,
                child: Text(
                  formatMinutesAsTime(hour * 60),
                  style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A read-only overlay for an imported Google Calendar event. Rendered
/// behind local [TimeBlock]s (added first in the Stack) and wrapped in
/// [IgnorePointer] since it isn't draggable, resizable, or deletable —
/// sync is one-way, so there's nothing local to mutate.
class _GoogleEventTile extends StatelessWidget {
  const _GoogleEventTile({super.key, required this.event});

  final GoogleCalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final top = event.startMinute * _minuteHeight;
    final height = (event.endMinute - event.startMinute) * _minuteHeight;
    return Positioned(
      top: top,
      left: _labelWidth + 4,
      right: 4,
      height: height,
      child: IgnorePointer(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.externalEventAccent.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.externalEventAccent, width: 1),
          ),
          alignment: Alignment.topLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event, size: 11, color: AppColors.externalEventAccent),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.externalEventAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeBlockTile extends ConsumerStatefulWidget {
  const _TimeBlockTile({super.key, required this.block});

  final TimeBlock block;

  @override
  ConsumerState<_TimeBlockTile> createState() => _TimeBlockTileState();
}

class _TimeBlockTileState extends ConsumerState<_TimeBlockTile> {
  double _resizeDeltaPx = 0;
  bool _resizing = false;

  Future<void> _confirmDelete() async {
    final block = widget.block;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(block.title),
        content: Text('${formatMinutesAsTime(block.startMinute)} - ${formatMinutesAsTime(block.endMinute)}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Close')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(dailyRepositoryProvider).delete(block.id);
    }
  }

  void _commitResize() {
    final block = widget.block;
    final deltaMinutes = (_resizeDeltaPx / _minuteHeight).round();
    final snappedEnd = _snapMinutesTo15((block.endMinute + deltaMinutes).toDouble());
    final clampedEnd = _clampInt(snappedEnd, block.startMinute + 15, _minutesPerDay);
    setState(() {
      _resizing = false;
      _resizeDeltaPx = 0;
    });
    ref.read(dailyRepositoryProvider).reschedule(
          block.id,
          startMinute: block.startMinute,
          endMinute: clampedEnd,
        );
  }

  @override
  Widget build(BuildContext context) {
    final block = widget.block;
    final top = block.startMinute * _minuteHeight;
    final baseHeight = (block.endMinute - block.startMinute) * _minuteHeight;
    final height = _resizing ? (baseHeight + _resizeDeltaPx).clamp(15 * _minuteHeight, _totalHeight - top) : baseHeight;

    return Positioned(
      top: top,
      left: _labelWidth + 4,
      right: 4,
      height: height,
      child: LongPressDraggable<_DraggedBlock>(
        data: _DraggedBlock(block),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 220, height: baseHeight, child: _BlockCard(block: block, dimmed: false)),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: _BlockCard(block: block, dimmed: true)),
        child: Stack(
          children: [
            Positioned.fill(
              bottom: 10,
              child: GestureDetector(onTap: _confirmDelete, child: _BlockCard(block: block, dimmed: false)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 10,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) => setState(() {
                  _resizing = true;
                  _resizeDeltaPx = 0;
                }),
                onVerticalDragUpdate: (details) => setState(() => _resizeDeltaPx += details.delta.dy),
                onVerticalDragEnd: (_) => _commitResize(),
                onVerticalDragCancel: () => setState(() {
                  _resizing = false;
                  _resizeDeltaPx = 0;
                }),
                child: Center(
                  child: Container(
                    width: 28,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard({required this.block, required this.dimmed});

  final TimeBlock block;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    // No subject assignment UI exists yet (a later feature owns that); until
    // then every block renders in a neutral graphite tone as specified,
    // except a light terracotta tint once a subjectId has already been set.
    final tint = block.subjectId == null ? AppColors.graphiteInk : AppColors.terracotta;
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: dimmed ? 0.35 : 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            block.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
          ),
          Text(
            '${formatMinutesAsTime(block.startMinute)}-${formatMinutesAsTime(block.endMinute)}',
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _WeeklyTodoPanel extends StatefulWidget {
  const _WeeklyTodoPanel({required this.todosAsync});

  final AsyncValue<List<WeeklyTodo>> todosAsync;

  @override
  State<_WeeklyTodoPanel> createState() => _WeeklyTodoPanelState();
}

class _WeeklyTodoPanelState extends State<_WeeklyTodoPanel> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              title: const Text("This week's to-dos"),
              subtitle: const Text('Drag one onto the grid to schedule it'),
              trailing: Icon(_expanded ? Icons.expand_more : Icons.expand_less),
              onTap: () => setState(() => _expanded = !_expanded),
            ),
            if (_expanded)
              SizedBox(
                height: 96,
                child: widget.todosAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (todos) {
                    if (todos.isEmpty) {
                      return const Center(child: Text('No to-dos this week yet.'));
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: todos.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => _WeeklyTodoChip(todo: todos[i]),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyTodoChip extends StatelessWidget {
  const _WeeklyTodoChip({required this.todo});

  final WeeklyTodo todo;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: SizedBox(
          width: 140,
          child: Text(
            todo.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(decoration: todo.done ? TextDecoration.lineThrough : null),
          ),
        ),
      ),
    );

    return LongPressDraggable<WeeklyTodo>(
      data: todo,
      feedback: Material(color: Colors.transparent, child: SizedBox(width: 140, child: card)),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
  }
}
