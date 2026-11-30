import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/features/matrix/presentation/matrix_screen.dart';

void main() {
  testWidgets('dragging an item card between quadrants moves it via drag target', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repository = MatrixRepository(db);
    final now = DateTime.now();

    await tester.runAsync(() => repository.create(
          year: now.year,
          month: now.month,
          title: 'Draggable task',
          quadrant: Quadrant.doNow,
        ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: MatrixScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    final itemFinder = find.text('Draggable task');
    final scheduleCell = find.byKey(const Key('quadrant-schedule'));

    expect(itemFinder, findsOneWidget);
    expect(scheduleCell, findsOneWidget);

    // LongPressDraggable needs ONE continuous gesture that stays down past
    // the long-press threshold before moving — tester.longPress() performs
    // its own complete down/up sequence, so calling it and then starting a
    // separate gesture afterward never actually triggers a drag; the drop
    // never fires and the item silently stays in its original quadrant.
    final gesture = await tester.startGesture(tester.getCenter(itemFinder));
    await tester.pump(const Duration(milliseconds: 600)); // past the long-press threshold
    await gesture.moveTo(tester.getCenter(scheduleCell));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    // DragTarget.onAcceptWithDetails calls setQuadrant() as a fire-and-forget
    // write from inside the fake-time zone (triggered by this gesture, not
    // by any runAsync block), so its stream-notify Timer needs an actual
    // fake-clock pump — a real delay via runAsync doesn't advance it.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    final updated = await tester.runAsync(() => repository.watchMonth(now.year, now.month).first);
    expect(updated!.single.quadrant, Quadrant.schedule);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
