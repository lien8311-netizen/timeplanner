import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../../core/utils/date_utils.dart';

class DailyRepository {
  DailyRepository(this._db);
  final AppDatabase _db;

  Stream<List<TimeBlock>> watchDay(DateTime day) {
    final normalized = dateOnly(day);
    return (_db.select(_db.timeBlocks)
          ..where((t) => t.date.equals(normalized))
          ..orderBy([(t) => OrderingTerm.asc(t.startMinute)]))
        .watch();
  }

  Stream<List<TimeBlock>> watchRange(DateTime start, DateTime end) {
    final from = dateOnly(start);
    final to = dateOnly(end);
    return (_db.select(_db.timeBlocks)
          ..where((t) => t.date.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm.asc(t.date), (t) => OrderingTerm.asc(t.startMinute)]))
        .watch();
  }

  /// Timeboxing: drag a weekly to-do onto the 24h grid to create a block.
  Future<int> createFromWeeklyTodo({
    required WeeklyTodo weeklyTodo,
    required DateTime day,
    required int startMinute,
    required int endMinute,
    int? subjectId,
  }) {
    return _db.into(_db.timeBlocks).insert(
          TimeBlocksCompanion.insert(
            weeklyTodoId: Value(weeklyTodo.id),
            subjectId: Value(subjectId),
            date: dateOnly(day),
            startMinute: startMinute,
            endMinute: endMinute,
            title: weeklyTodo.title,
          ),
        );
  }

  Future<int> createFreeform({
    required DateTime day,
    required int startMinute,
    required int endMinute,
    required String title,
    int? subjectId,
    String? notes,
  }) {
    return _db.into(_db.timeBlocks).insert(
          TimeBlocksCompanion.insert(
            date: dateOnly(day),
            startMinute: startMinute,
            endMinute: endMinute,
            title: title,
            subjectId: Value(subjectId),
            notes: Value(notes),
          ),
        );
  }

  /// Drag-to-move or drag-handle-to-resize on the 24h grid.
  Future<void> reschedule(int id, {required int startMinute, required int endMinute}) {
    return (_db.update(_db.timeBlocks)..where((t) => t.id.equals(id))).write(
      TimeBlocksCompanion(startMinute: Value(startMinute), endMinute: Value(endMinute)),
    );
  }

  Future<void> assignSubject(int id, int? subjectId) {
    return (_db.update(_db.timeBlocks)..where((t) => t.id.equals(id)))
        .write(TimeBlocksCompanion(subjectId: Value(subjectId)));
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.timeBlocks)..where((t) => t.id.equals(id))).go();
}
