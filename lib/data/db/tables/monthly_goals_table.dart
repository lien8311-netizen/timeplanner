import 'package:drift/drift.dart';
import 'yearly_goals_table.dart';

class MonthlyGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get yearlyGoalId =>
      integer().nullable().references(YearlyGoals, #id, onDelete: KeyAction.setNull)();
  IntColumn get year => integer()();
  IntColumn get month => integer()(); // 1-12
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
