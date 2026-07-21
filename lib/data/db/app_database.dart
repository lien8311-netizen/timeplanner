import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/subjects_table.dart';
import 'tables/yearly_goals_table.dart';
import 'tables/monthly_goals_table.dart';
import 'tables/matrix_items_table.dart';
import 'tables/weekly_todos_table.dart';
import 'tables/time_blocks_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Subjects,
    YearlyGoals,
    MonthlyGoals,
    MatrixItems,
    WeeklyTodos,
    TimeBlocks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory constructor for tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // sqlite3 does not enforce foreign key constraints (and therefore
        // the onDelete: KeyAction.setNull behavior declared on the tables)
        // unless this pragma is explicitly turned on for every connection.
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'timeplanner');
  }
}
