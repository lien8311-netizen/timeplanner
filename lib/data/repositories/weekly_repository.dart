import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../../core/utils/date_utils.dart';

class WeeklyRepository {
  WeeklyRepository(this._db);
  final AppDatabase _db;

  Stream<List<WeeklyTodo>> watchWeek(DateTime weekStart) {
    final normalized = startOfWeek(weekStart);
    return (_db.select(_db.weeklyTodos)
          ..where((t) => t.weekStartDate.equals(normalized))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// Pulls this month's not-yet-surfaced Eisenhower matrix items (Q1/Q2 —
  /// do-now and schedule) into the given week's to-do list. Idempotent:
  /// items already linked to a weekly todo in this week are skipped.
  Future<void> populateFromMatrix(DateTime weekStart, List<MatrixItem> monthItems) async {
    final normalized = startOfWeek(weekStart);
    final existing = await (_db.select(_db.weeklyTodos)
          ..where((t) => t.weekStartDate.equals(normalized) & t.matrixItemId.isNotNull()))
        .get();
    final alreadyLinked = existing.map((e) => e.matrixItemId).toSet();

    final actionable = monthItems.where(
      (m) => (m.quadrant.index == 0 || m.quadrant.index == 1) && !m.done,
    );

    await _db.batch((batch) {
      for (final item in actionable) {
        if (alreadyLinked.contains(item.id)) continue;
        batch.insert(
          _db.weeklyTodos,
          WeeklyTodosCompanion.insert(
            matrixItemId: Value(item.id),
            weekStartDate: normalized,
            title: item.title,
          ),
        );
      }
    });
  }

  Future<int> createManual(DateTime weekStart, String title) {
    return _db.into(_db.weeklyTodos).insert(
          WeeklyTodosCompanion.insert(
            weekStartDate: startOfWeek(weekStart),
            title: title,
          ),
        );
  }

  Future<void> setDone(int id, bool done) {
    return (_db.update(_db.weeklyTodos)..where((t) => t.id.equals(id)))
        .write(WeeklyTodosCompanion(done: Value(done)));
  }

  Future<void> reorder(int id, int sortOrder) {
    return (_db.update(_db.weeklyTodos)..where((t) => t.id.equals(id)))
        .write(WeeklyTodosCompanion(sortOrder: Value(sortOrder)));
  }

  Future<void> rename(int id, String title) {
    return (_db.update(_db.weeklyTodos)..where((t) => t.id.equals(id)))
        .write(WeeklyTodosCompanion(title: Value(title)));
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.weeklyTodos)..where((t) => t.id.equals(id))).go();
}
