import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/features/matrix/presentation/matrix_screen.dart';

/// Seeds one item in [Quadrant.doNow] titled [title] and pumps [MatrixScreen]
/// on top of an in-memory db, returning both so the test can drive a gesture
/// and then assert against the repository. Shared by both tests below,
/// which differ only in gesture timing (fast swipe vs. slow held drag).
Future<(AppDatabase, MatrixRepository)> _pumpMatrixWithItem(
  WidgetTester tester, {
  required String title,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final repository = MatrixRepository(db);
  final now = DateTime.now();

  await tester.runAsync(() => repository.create(
        year: now.year,
        month: now.month,
        title: title,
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

  return (db, repository);
}

Future<void> _unmountAndClose(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
  await db.close();
}

void main() {
  testWidgets('a quick rightward swipe reclassifies doNow -> schedule', (tester) async {
    final (db, repository) = await _pumpMatrixWithItem(tester, title: 'Swipeable task');

    final itemFinder = find.text('Swipeable task');
    expect(itemFinder, findsOneWidget);

    // Fast, decisive rightward swipe — explicit timestamps close together,
    // unlike the long-press-drag test's deliberate 600ms hold. Well under
    // the 400ms quick-swipe window in _SwipeableItemRowState, so this
    // should be read as "reclassify", not "start a long-press drag".
    //
    // TestGesture events default timeStamp to Duration.zero regardless of
    // how much you tester.pump() in between — the fake-async clock that
    // pump() advances drives recognizer Timers (e.g. LongPressGestureRecognizer's
    // internal long-press Timer), but does NOT retroactively stamp events
    // dispatched without an explicit timeStamp. Passing it explicitly here
    // is what makes this test actually exercise the elapsed-time check.
    final gesture = await tester.startGesture(tester.getCenter(itemFinder));
    await gesture.moveBy(const Offset(120, 0), timeStamp: const Duration(milliseconds: 30));
    await tester.pump();
    await gesture.up(timeStamp: const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final updated = await tester.runAsync(() => repository.watchMonth(now.year, now.month).first);
    expect(updated!.single.quadrant, Quadrant.schedule);

    await _unmountAndClose(tester, db);
  });

  testWidgets('a slow held drag past the swipe window is not treated as a swipe', (tester) async {
    final (db, repository) = await _pumpMatrixWithItem(tester, title: 'Long-press task');

    final itemFinder = find.text('Long-press task');
    final gesture = await tester.startGesture(tester.getCenter(itemFinder));
    // Hold well past both the long-press threshold and the swipe window
    // before moving, then release without reaching a drop target — this
    // should trigger neither the swipe-reclassify path nor a successful
    // drag-and-drop (no DragTarget accepted it), so the item stays put.
    // Explicit increasing timeStamps (see the comment in the test above)
    // are what actually make the elapsed-time check see this as "slow".
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(120, 0), timeStamp: const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up(timeStamp: const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final updated = await tester.runAsync(() => repository.watchMonth(now.year, now.month).first);
    expect(updated!.single.quadrant, Quadrant.doNow);

    await _unmountAndClose(tester, db);
  });
}
