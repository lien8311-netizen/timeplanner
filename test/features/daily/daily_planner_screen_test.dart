import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/daily_repository.dart';
import 'package:timeplanner/features/daily/application/daily_providers.dart';
import 'package:timeplanner/features/daily/presentation/daily_planner_screen.dart';

// A fixed Monday, independent of whatever "today" happens to be when the
// suite runs.
final _testDay = DateTime(2026, 7, 20);

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  Future<ProviderContainer> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: DailyPlannerScreen()),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DailyPlannerScreen)),
    );
    container.read(selectedDayProvider.notifier).set(_testDay);
    // One pump rebuilds with the new selected day, but timeBlocksForDayProvider
    // is a StreamProvider — its first value arrives via a Drift query Future,
    // which needs an extra pump to resolve before the grid replaces the
    // loading spinner.
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('renders an empty 24h grid without overflow or exceptions', (tester) async {
    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(DailyPlannerScreen), findsOneWidget);
    // 24 hour labels, one per row of the grid.
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('23:00'), findsOneWidget);

    // Drift's live-query stream cancels its subscription via a real
    // zero-duration Timer, which flutter_test's FakeAsync zone never fires
    // unless the fake clock is advanced past it (a bare pump() doesn't
    // count) — otherwise db.close() deadlocks for the full test timeout.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });

  testWidgets('shows a time block created via the repository', (tester) async {
    await pumpScreen(tester);

    final repo = DailyRepository(db);
    await tester.runAsync(() async {
      await repo.createFreeform(
        day: _testDay,
        startMinute: 9 * 60,
        endMinute: 10 * 60,
        title: 'Deep work block',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('Deep work block'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
