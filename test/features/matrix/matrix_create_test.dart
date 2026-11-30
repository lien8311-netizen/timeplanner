import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/features/matrix/presentation/matrix_screen.dart';

// Each interaction pattern (create/move/drag/FAB) lives in its own file so
// every test gets a fully independent flutter_tester process — running them
// in one shared file, this specific screen's 4th test consistently stalled
// for minutes despite passing in isolation, pointing to state (Timers,
// gesture-arena) bleeding across tests within the same process rather than
// a bug in any single interaction.

void main() {
  testWidgets('creating an item shows it under its quadrant', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repository = MatrixRepository(db);
    final now = DateTime.now();

    await tester.runAsync(() => repository.create(
          year: now.year,
          month: now.month,
          title: 'Finish problem set',
          quadrant: Quadrant.doNow,
        ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: MatrixScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Finish problem set'), findsOneWidget);

    final doNowCell = find.byKey(const Key('quadrant-doNow'));
    expect(doNowCell, findsOneWidget);
    expect(
      find.descendant(of: doNowCell, matching: find.text('Finish problem set')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
