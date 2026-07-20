import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';

part 'daily_providers.g.dart';

// timeBlocksForDayProvider/weeklyTodosForWeekProvider below are hand-written
// (plain StreamProvider.family, not @riverpod codegen): riverpod_generator
// 4.0.4 throws InvalidTypeException when a drift_dev-generated data class
// (e.g. TimeBlock, WeeklyTodo) is used as an @riverpod-annotated function's
// return type — see lib/features/goals/application/goals_providers.dart for
// the original reproduction/writeup of this upstream incompatibility.
// Plain-DateTime state below is unaffected and keeps using @riverpod codegen.

@riverpod
class SelectedDay extends _$SelectedDay {
  @override
  DateTime build() => dateOnly(DateTime.now());

  void set(DateTime day) => state = dateOnly(day);
}

final timeBlocksForDayProvider = StreamProvider.family<List<TimeBlock>, DateTime>((ref, day) {
  return ref.watch(dailyRepositoryProvider).watchDay(day);
});

final weeklyTodosForWeekProvider = StreamProvider.family<List<WeeklyTodo>, DateTime>((ref, weekStart) {
  return ref.watch(weeklyRepositoryProvider).watchWeek(weekStart);
});
