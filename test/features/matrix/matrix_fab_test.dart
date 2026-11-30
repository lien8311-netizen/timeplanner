import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/features/matrix/presentation/matrix_screen.dart';

void main() {
  testWidgets('creating an item via the FAB dialog defaults to Do Now', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: MatrixScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'New from dialog');
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('New from dialog'), findsOneWidget);
    final doNowCell = find.byKey(const Key('quadrant-doNow'));
    expect(
      find.descendant(of: doNowCell, matching: find.text('New from dialog')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
