import 'package:drift/drift.dart';
import 'matrix_items_table.dart';

class WeeklyTodos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matrixItemId =>
      integer().nullable().references(MatrixItems, #id, onDelete: KeyAction.setNull)();
  /// Always normalized to the Monday of the target week (date-only).
  DateTimeColumn get weekStartDate => dateTime()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
