import 'package:drift/drift.dart';
import 'monthly_goals_table.dart';

/// Eisenhower matrix quadrants. Order matters: index is persisted as an int.
enum Quadrant { doNow, schedule, delegate, eliminate }

class MatrixItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthlyGoalId =>
      integer().nullable().references(MonthlyGoals, #id, onDelete: KeyAction.setNull)();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  IntColumn get quadrant => intEnum<Quadrant>()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
