import 'package:drift/drift.dart';
import 'weekly_todos_table.dart';
import 'subjects_table.dart';

/// Where a time block originated, so sync can tell local-only rows apart
/// from ones mirrored from Google Calendar.
enum BlockSource { local, google }

class TimeBlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get weeklyTodoId =>
      integer().nullable().references(WeeklyTodos, #id, onDelete: KeyAction.setNull)();
  IntColumn get subjectId =>
      integer().nullable().references(Subjects, #id, onDelete: KeyAction.setNull)();
  /// Date-only (time component zeroed); the 24h grid position is expressed
  /// separately via startMinute/endMinute to avoid timezone/DST ambiguity.
  DateTimeColumn get date => dateTime()();
  IntColumn get startMinute => integer()(); // minutes since midnight, 0-1439
  IntColumn get endMinute => integer()(); // exclusive, 1-1440
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get notes => text().nullable()();
  IntColumn get source => intEnum<BlockSource>().withDefault(const Constant(0))();
  TextColumn get googleEventId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
