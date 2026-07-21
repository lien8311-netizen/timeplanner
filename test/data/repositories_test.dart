import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/repositories/goals_repository.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/data/repositories/weekly_repository.dart';
import 'package:timeplanner/data/repositories/daily_repository.dart';
import 'package:timeplanner/data/repositories/study_stats_repository.dart';
import 'package:timeplanner/data/repositories/subjects_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('goals -> matrix -> weekly -> daily -> study stats pipeline', () async {
    final goals = GoalsRepository(db);
    final matrix = MatrixRepository(db);
    final weekly = WeeklyRepository(db);
    final daily = DailyRepository(db);
    final subjects = SubjectsRepository(db);
    final stats = StudyStatsRepository(db);

    final yearlyId = await goals.createYearlyGoal(year: 2026, title: 'Learn Flutter');
    final monthlyId = await goals.createMonthlyGoal(
      yearlyGoalId: yearlyId,
      year: 2026,
      month: 7,
      title: 'Ship the daily planner',
    );

    final matrixId = await matrix.create(
      monthlyGoalId: monthlyId,
      year: 2026,
      month: 7,
      title: 'Build 24h timebox grid',
      quadrant: Quadrant.doNow,
    );

    final monthItems = await matrix.watchMonth(2026, 7).first;
    expect(monthItems, hasLength(1));
    expect(monthItems.single.id, matrixId);

    final weekStart = DateTime(2026, 7, 20); // a Monday
    await weekly.populateFromMatrix(weekStart, monthItems);
    final weekTodos = await weekly.watchWeek(weekStart).first;
    expect(weekTodos, hasLength(1));
    expect(weekTodos.single.matrixItemId, matrixId);
    expect(weekTodos.single.title, 'Build 24h timebox grid');

    // Re-running populate must not duplicate the already-linked item.
    await weekly.populateFromMatrix(weekStart, monthItems);
    expect(await weekly.watchWeek(weekStart).first, hasLength(1));

    final subjectId = await subjects.create(name: 'Coding', colorArgb: 0xFFC96342);

    await daily.createFromWeeklyTodo(
      weeklyTodo: weekTodos.single,
      day: weekStart,
      startMinute: 9 * 60,
      endMinute: 11 * 60,
      subjectId: subjectId,
    );

    final blocks = await daily.watchDay(weekStart).first;
    expect(blocks, hasLength(1));
    expect(blocks.single.startMinute, 9 * 60);
    expect(blocks.single.endMinute, 11 * 60);

    final durations = await stats.watchDay(weekStart).first;
    expect(durations, hasLength(1));
    expect(durations.single.subjectId, subjectId);
    expect(durations.single.totalMinutes, 120);
  });

  test('foreign key onDelete: setNull is actually enforced by sqlite3', () async {
    // sqlite3 does not enforce declared foreign keys unless
    // `PRAGMA foreign_keys = ON` is issued per-connection (see
    // AppDatabase.migration.beforeOpen). Without it, deleting a parent row
    // silently leaves dangling ids in the child row instead of nulling them.
    final goals = GoalsRepository(db);
    final matrix = MatrixRepository(db);

    final monthlyId = await goals.createMonthlyGoal(
      year: 2026,
      month: 7,
      title: 'Ship the daily planner',
    );
    final matrixId = await matrix.create(
      monthlyGoalId: monthlyId,
      year: 2026,
      month: 7,
      title: 'Build 24h timebox grid',
      quadrant: Quadrant.doNow,
    );

    await goals.deleteMonthlyGoal(monthlyId);

    final item =
        await (db.select(db.matrixItems)..where((t) => t.id.equals(matrixId))).getSingle();
    expect(item.monthlyGoalId, isNull);
  });
}
