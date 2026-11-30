import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/study_stats_repository.dart';
import '../application/study_stats_providers.dart';

class StudyStatsScreen extends StatelessWidget {
  const StudyStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Study stats'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Day'), Tab(text: 'Week'), Tab(text: 'Month')],
          ),
        ),
        body: const TabBarView(
          children: [_DayTab(), _WeekTab(), _MonthTab()],
        ),
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.label, required this.onPrev, required this.onNext});

  final String label;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(onPressed: onPrev, icon: const Icon(Icons.chevron_left)),
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }
}

class _DayTab extends ConsumerStatefulWidget {
  const _DayTab();

  @override
  ConsumerState<_DayTab> createState() => _DayTabState();
}

class _DayTabState extends ConsumerState<_DayTab> {
  DateTime _day = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final durationsAsync = ref.watch(dayDurationsProvider(_day));
    return Column(
      children: [
        _PeriodHeader(
          label: '${_weekdayName(_day.weekday)} ${_day.day}/${_day.month}/${_day.year}',
          onPrev: () => setState(() => _day = _day.subtract(const Duration(days: 1))),
          onNext: () => setState(() => _day = _day.add(const Duration(days: 1))),
        ),
        Expanded(
          child: durationsAsync.when(
            data: (durations) => _BreakdownView(subjects: subjects, durations: durations),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Failed to load: $error')),
          ),
        ),
      ],
    );
  }
}

class _WeekTab extends ConsumerStatefulWidget {
  const _WeekTab();

  @override
  ConsumerState<_WeekTab> createState() => _WeekTabState();
}

class _WeekTabState extends ConsumerState<_WeekTab> {
  DateTime _weekStart = startOfWeek(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final durationsAsync = ref.watch(weekDurationsProvider(_weekStart));
    final weekEnd = endOfWeek(_weekStart);
    final breakdownAsync =
        ref.watch(dailyBreakdownProvider((start: _weekStart, end: weekEnd)));
    final days = _daysBetween(_weekStart, weekEnd);

    return Column(
      children: [
        _PeriodHeader(
          label: 'Week of ${_weekStart.day}/${_weekStart.month}/${_weekStart.year}',
          onPrev: () => setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7))),
          onNext: () => setState(() => _weekStart = _weekStart.add(const Duration(days: 7))),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                durationsAsync.when(
                  data: (durations) => _BreakdownView(subjects: subjects, durations: durations),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Failed to load: $error'),
                  ),
                ),
                const Divider(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: breakdownAsync.when(
                    data: (breakdown) => _StackedBarChart(
                      subjects: subjects,
                      breakdown: breakdown,
                      days: days,
                      labelForDay: (d) => _weekdayShort(d.weekday),
                    ),
                    loading: () => const SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => Text('Failed to load: $error'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthTab extends ConsumerStatefulWidget {
  const _MonthTab();

  @override
  ConsumerState<_MonthTab> createState() => _MonthTabState();
}

class _MonthTabState extends ConsumerState<_MonthTab> {
  late int _year = DateTime.now().year;
  late int _month = DateTime.now().month;

  void _shiftMonth(int delta) {
    setState(() {
      final total = (_year * 12 + (_month - 1)) + delta;
      _year = total ~/ 12;
      _month = (total % 12) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final durationsAsync = ref.watch(monthDurationsProvider((year: _year, month: _month)));
    final monthStart = DateTime(_year, _month, 1);
    final monthEnd = DateTime(_year, _month + 1, 0);
    final breakdownAsync =
        ref.watch(dailyBreakdownProvider((start: monthStart, end: monthEnd)));
    final days = _daysBetween(monthStart, monthEnd);

    return Column(
      children: [
        _PeriodHeader(
          label: '${_monthName(_month)} $_year',
          onPrev: () => _shiftMonth(-1),
          onNext: () => _shiftMonth(1),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                durationsAsync.when(
                  data: (durations) => _BreakdownView(subjects: subjects, durations: durations),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Failed to load: $error'),
                  ),
                ),
                const Divider(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: breakdownAsync.when(
                    data: (breakdown) => _StackedBarChart(
                      subjects: subjects,
                      breakdown: breakdown,
                      days: days,
                      // Every day would be unreadable crammed into a month-wide chart.
                      labelForDay: (d) => d.day % 5 == 1 ? '${d.day}' : '',
                    ),
                    loading: () => const SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => Text('Failed to load: $error'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pie chart + legend for a single period's subject-duration breakdown.
/// Shared by the Day/Week/Month tabs.
class _BreakdownView extends StatelessWidget {
  const _BreakdownView({required this.subjects, required this.durations});

  final List<Subject> subjects;
  final List<SubjectDuration> durations;

  @override
  Widget build(BuildContext context) {
    final entries = durations.where((d) => d.totalMinutes > 0).toList()
      ..sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    if (entries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('No study time logged yet for this period.')),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 44,
                sections: [
                  for (final entry in entries)
                    PieChartSectionData(
                      value: entry.totalMinutes.toDouble(),
                      color: _colorForSubjectId(context, subjects, entry.subjectId),
                      showTitle: false,
                      radius: 56,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final entry in entries)
            _LegendRow(
              color: _colorForSubjectId(context, subjects, entry.subjectId),
              label: _labelForSubjectId(subjects, entry.subjectId),
              minutes: entry.totalMinutes,
            ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label, required this.minutes});

  final Color color;
  final String label;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(_formatDuration(minutes)),
        ],
      ),
    );
  }
}

/// Stacked bar chart of per-day subject totals across [days], fed by
/// [StudyStatsRepository.watchDailyBreakdown].
class _StackedBarChart extends StatelessWidget {
  const _StackedBarChart({
    required this.subjects,
    required this.breakdown,
    required this.days,
    required this.labelForDay,
  });

  final List<Subject> subjects;
  final List<({DateTime date, int? subjectId, int totalMinutes})> breakdown;
  final List<DateTime> days;
  final String Function(DateTime day) labelForDay;

  @override
  Widget build(BuildContext context) {
    final hasData = breakdown.any((b) => b.totalMinutes > 0);
    if (!hasData) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('No daily data to chart yet.')),
      );
    }

    final subjectIds = <int?>{
      for (final b in breakdown)
        if (b.totalMinutes > 0) b.subjectId,
    }.toList()
      ..sort((a, b) {
        if (a == null) return 1;
        if (b == null) return -1;
        return a.compareTo(b);
      });

    var maxY = 0.0;
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      var cumulative = 0.0;
      final stackItems = <BarChartRodStackItem>[];
      for (final id in subjectIds) {
        final minutes = breakdown
            .where((b) => b.date == day && b.subjectId == id)
            .fold<int>(0, (sum, b) => sum + b.totalMinutes);
        if (minutes <= 0) continue;
        stackItems.add(
          BarChartRodStackItem(
            cumulative,
            cumulative + minutes,
            _colorForSubjectId(context, subjects, id),
          ),
        );
        cumulative += minutes;
      }
      if (cumulative > maxY) maxY = cumulative;
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(toY: cumulative, rodStackItems: stackItems, width: 14),
          ],
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxY <= 0 ? 1 : maxY * 1.15,
          barGroups: groups,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                _formatDuration(rod.toY.round()),
                const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= days.length) return const SizedBox.shrink();
                  final label = labelForDay(days[index]);
                  if (label.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(label, style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Subject? _findSubject(List<Subject> subjects, int? id) {
  if (id == null) return null;
  for (final subject in subjects) {
    if (subject.id == id) return subject;
  }
  return null;
}

Color _colorForSubjectId(BuildContext context, List<Subject> subjects, int? id) {
  final subject = _findSubject(subjects, id);
  if (subject == null) return Theme.of(context).colorScheme.outlineVariant;
  return Color(subject.colorArgb);
}

String _labelForSubjectId(List<Subject> subjects, int? id) {
  return _findSubject(subjects, id)?.name ?? 'Unassigned';
}

String _formatDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h}h ${m}m';
}

List<DateTime> _daysBetween(DateTime start, DateTime end) {
  final days = <DateTime>[];
  var d = dateOnly(start);
  final last = dateOnly(end);
  while (!d.isAfter(last)) {
    days.add(d);
    d = d.add(const Duration(days: 1));
  }
  return days;
}

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdayShortNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _weekdayName(int weekday) => _weekdayNames[weekday - 1];

String _weekdayShort(int weekday) => _weekdayShortNames[weekday - 1];

String _monthName(int month) => _monthNames[month - 1];
