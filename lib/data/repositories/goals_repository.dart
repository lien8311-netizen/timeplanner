import 'package:drift/drift.dart';
import '../db/app_database.dart';

class GoalsRepository {
  GoalsRepository(this._db);
  final AppDatabase _db;

  // --- Yearly goals ---

  Stream<List<YearlyGoal>> watchYearlyGoals(int year) {
    return (_db.select(_db.yearlyGoals)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<int> createYearlyGoal({
    required int year,
    required String title,
    String? description,
    int? colorArgb,
  }) {
    return _db.into(_db.yearlyGoals).insert(
          YearlyGoalsCompanion.insert(
            year: year,
            title: title,
            description: Value(description),
            colorArgb: Value(colorArgb),
          ),
        );
  }

  Future<void> updateYearlyGoal(YearlyGoal goal) =>
      _db.update(_db.yearlyGoals).replace(goal);

  Future<void> deleteYearlyGoal(int id) =>
      (_db.delete(_db.yearlyGoals)..where((t) => t.id.equals(id))).go();

  // --- Monthly goals ---

  Stream<List<MonthlyGoal>> watchMonthlyGoals(int year, int month) {
    return (_db.select(_db.monthlyGoals)
          ..where((t) => t.year.equals(year) & t.month.equals(month))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Stream<List<MonthlyGoal>> watchMonthlyGoalsForYearlyGoal(int yearlyGoalId) {
    return (_db.select(_db.monthlyGoals)
          ..where((t) => t.yearlyGoalId.equals(yearlyGoalId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<int> createMonthlyGoal({
    int? yearlyGoalId,
    required int year,
    required int month,
    required String title,
    String? description,
  }) {
    return _db.into(_db.monthlyGoals).insert(
          MonthlyGoalsCompanion.insert(
            yearlyGoalId: Value(yearlyGoalId),
            year: year,
            month: month,
            title: title,
            description: Value(description),
          ),
        );
  }

  Future<void> updateMonthlyGoal(MonthlyGoal goal) =>
      _db.update(_db.monthlyGoals).replace(goal);

  Future<void> deleteMonthlyGoal(int id) =>
      (_db.delete(_db.monthlyGoals)..where((t) => t.id.equals(id))).go();
}
