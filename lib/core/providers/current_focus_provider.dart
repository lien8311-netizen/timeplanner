import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../utils/date_utils.dart';

part 'current_focus_provider.g.dart';

/// The single day the Overview dashboard is "focused" on. Month and week
/// are derived from it (below) so the matrix/weekly/daily panels on the
/// overview screen always agree on which period they're showing, instead of
/// each keeping its own independent selector the way the standalone
/// per-feature screens do (goals' SelectedYear/SelectedMonth, matrix's
/// SelectedMatrixYear/SelectedMatrixMonth, weekly's SelectedWeek, daily's
/// SelectedDay) — those remain as-is for their own screens, which are free
/// to be browsed independently of the overview.
@riverpod
class CurrentFocusDay extends _$CurrentFocusDay {
  @override
  DateTime build() => dateOnly(DateTime.now());

  void set(DateTime day) => state = dateOnly(day);

  void shiftDays(int delta) => state = dateOnly(state.add(Duration(days: delta)));
}

typedef YearMonth = ({int year, int month});

final currentFocusYearMonthProvider = Provider<YearMonth>((ref) {
  final day = ref.watch(currentFocusDayProvider);
  return (year: day.year, month: day.month);
});

final currentFocusWeekStartProvider = Provider<DateTime>((ref) {
  final day = ref.watch(currentFocusDayProvider);
  return startOfWeek(day);
});
