import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../db/tables/matrix_items_table.dart' show Quadrant;

class MatrixRepository {
  MatrixRepository(this._db);
  final AppDatabase _db;

  Stream<List<MatrixItem>> watchMonth(int year, int month) {
    return (_db.select(_db.matrixItems)
          ..where((t) => t.year.equals(year) & t.month.equals(month))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<int> create({
    int? monthlyGoalId,
    required int year,
    required int month,
    required String title,
    required Quadrant quadrant,
  }) {
    return _db.into(_db.matrixItems).insert(
          MatrixItemsCompanion.insert(
            monthlyGoalId: Value(monthlyGoalId),
            year: year,
            month: month,
            title: title,
            quadrant: quadrant,
          ),
        );
  }

  /// Moves an item to a different quadrant (drag-between-quadrants / swipe classification).
  Future<void> setQuadrant(int id, Quadrant quadrant) {
    return (_db.update(_db.matrixItems)..where((t) => t.id.equals(id)))
        .write(MatrixItemsCompanion(quadrant: Value(quadrant)));
  }

  Future<void> setDone(int id, bool done) {
    return (_db.update(_db.matrixItems)..where((t) => t.id.equals(id)))
        .write(MatrixItemsCompanion(done: Value(done)));
  }

  Future<void> reorder(int id, int sortOrder) {
    return (_db.update(_db.matrixItems)..where((t) => t.id.equals(id)))
        .write(MatrixItemsCompanion(sortOrder: Value(sortOrder)));
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.matrixItems)..where((t) => t.id.equals(id))).go();
}
