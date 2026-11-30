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
  testWidgets('moving an item to a different quadrant updates the list', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repository = MatrixRepository(db);
    final now = DateTime.now();

    final id = (await tester.runAsync(() => repository.create(
          year: now.year,
          month: now.month,
          title: 'Delegate the reading',
          quadrant: Quadrant.doNow,
        )))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: MatrixScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    var doNowCell = find.byKey(const Key('quadrant-doNow'));
    var delegateCell = find.byKey(const Key('quadrant-delegate'));
    expect(
      find.descendant(of: doNowCell, matching: find.text('Delegate the reading')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: delegateCell, matching: find.text('Delegate the reading')),
      findsNothing,
    );

    await tester.runAsync(() => repository.setQuadrant(id, Quadrant.delegate));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    doNowCell = find.byKey(const Key('quadrant-doNow'));
    delegateCell = find.byKey(const Key('quadrant-delegate'));
    expect(
      find.descendant(of: doNowCell, matching: find.text('Delegate the reading')),
      findsNothing,
    );
    expect(
      find.descendant(of: delegateCell, matching: find.text('Delegate the reading')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
