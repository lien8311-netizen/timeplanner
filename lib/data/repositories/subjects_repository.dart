import 'package:drift/drift.dart';
import '../db/app_database.dart';

class SubjectsRepository {
  SubjectsRepository(this._db);
  final AppDatabase _db;

  Stream<List<Subject>> watchAll({bool includeArchived = false}) {
    final q = _db.select(_db.subjects)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    if (!includeArchived) {
      q.where((t) => t.archived.equals(false));
    }
    return q.watch();
  }

  Future<int> create({required String name, required int colorArgb}) {
    return _db.into(_db.subjects).insert(
          SubjectsCompanion.insert(name: name, colorArgb: colorArgb),
        );
  }

  Future<void> update(Subject subject) => _db.update(_db.subjects).replace(subject);

  Future<void> archive(int id) => (_db.update(_db.subjects)..where((t) => t.id.equals(id)))
      .write(const SubjectsCompanion(archived: Value(true)));

  Future<void> delete(int id) =>
      (_db.delete(_db.subjects)..where((t) => t.id.equals(id))).go();
}
