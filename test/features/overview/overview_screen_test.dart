import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/daily_repository.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/data/repositories/weekly_repository.dart';
import 'package:timeplanner/features/daily/presentation/daily_planner_screen.dart';
import 'package:timeplanner/features/matrix/presentation/matrix_screen.dart';
import 'package:timeplanner/features/overview/presentation/overview_screen.dart';
import 'package:timeplanner/features/weekly/presentation/weekly_screen.dart';

void main() {
  testWidgets('overview shows seeded matrix, weekly, and daily content and opens each full screen',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.now();

    await tester.runAsync(() async {
      await MatrixRepository(db).create(
        year: now.year,
        month: now.month,
        title: 'Plan the sprint',
        quadrant: Quadrant.doNow,
      );
      await WeeklyRepository(db).createManual(now, 'Read chapter 5');
      await DailyRepository(db).createFreeform(
        day: now,
        startMinute: 9 * 60,
        endMinute: 10 * 60,
        title: 'Deep work',
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: OverviewScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.textContaining('Matrix'), findsOneWidget);
    expect(find.textContaining('This Week'), findsOneWidget);
    // "Today" appears twice: the AppBar's jump-to-today button and the
    // daily section's card title.
    expect(find.text('Today'), findsNWidgets(2));

    expect(find.text('Plan the sprint'), findsOneWidget);
    expect(find.text('Read chapter 5'), findsOneWidget);
    expect(find.text('Deep work'), findsOneWidget);

    final openButtons = find.byIcon(Icons.open_in_full);
    expect(openButtons, findsNWidgets(3));

    await tester.tap(openButtons.at(0));
    await tester.pumpAndSettle();
    expect(find.byType(MatrixScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(MatrixScreen))).pop();
    await tester.pumpAndSettle();

    await tester.tap(openButtons.at(1));
    await tester.pumpAndSettle();
    expect(find.byType(WeeklyScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(WeeklyScreen))).pop();
    await tester.pumpAndSettle();

    await tester.tap(openButtons.at(2));
    await tester.pumpAndSettle();
    expect(find.byType(DailyPlannerScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(DailyPlannerScreen))).pop();
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
