import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';

part 'goals_providers.g.dart';

// The list-returning providers below are hand-written (plain
// StreamProvider.family, not @riverpod codegen): riverpod_generator 4.0.4
// throws InvalidTypeException when a drift_dev-generated data class (e.g.
// YearlyGoal) is used as a provider's return type — reproduced with a
// minimal drift table, so it's a genuine upstream incompatibility, not a
// mistake in our schema. Plain-int state below is unaffected and keeps
// using @riverpod codegen.

@riverpod
class SelectedYear extends _$SelectedYear {
  @override
  int build() => DateTime.now().year;

  void set(int year) => state = year;
}

@riverpod
class SelectedMonth extends _$SelectedMonth {
  @override
  int build() => DateTime.now().month;

  void set(int month) => state = month;
}

final yearlyGoalsForYearProvider = StreamProvider.family<List<YearlyGoal>, int>((ref, year) {
  return ref.watch(goalsRepositoryProvider).watchYearlyGoals(year);
});

final monthlyGoalsForYearlyGoalProvider =
    StreamProvider.family<List<MonthlyGoal>, int>((ref, yearlyGoalId) {
  return ref.watch(goalsRepositoryProvider).watchMonthlyGoalsForYearlyGoal(yearlyGoalId);
});

typedef YearMonth = ({int year, int month});

final monthlyGoalsForMonthProvider =
    StreamProvider.family<List<MonthlyGoal>, YearMonth>((ref, ym) {
  return ref.watch(goalsRepositoryProvider).watchMonthlyGoals(ym.year, ym.month);
});
