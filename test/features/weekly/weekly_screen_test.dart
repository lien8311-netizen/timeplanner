import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/core/utils/date_utils.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/db/tables/matrix_items_table.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/matrix_repository.dart';
import 'package:timeplanner/features/weekly/presentation/weekly_screen.dart';

void main() {
  late AppDatabase db;
  final weekStart = startOfWeek(DateTime.now());

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: WeeklyScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Drift's live queries notify listeners (and cancel subscriptions on
  // dispose) through a real zero-duration Timer. flutter_test's default
  // FakeAsync zone never fires that Timer unless the fake clock is advanced
  // past it, so any tap that triggers a DB write the UI must react to needs
  // to happen inside tester.runAsync (a real, unfaked zone) before pumping.
  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.runAsync(() async {
      await tester.tap(finder);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  // Same Timer wrinkle applies to disposing the live query's stream
  // subscription on unmount: pump with a non-zero duration (a bare pump()
  // never advances the fake clock) so the cancel-timer fires before the db
  // is closed underneath it.
  Future<void> unmountAndClose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  }

  testWidgets('pull from matrix surfaces a Q1 item in the weekly list', (tester) async {
    final matrixRepo = MatrixRepository(db);
    await matrixRepo.create(
      year: weekStart.year,
      month: weekStart.month,
      title: 'Finish problem set',
      quadrant: Quadrant.doNow,
    );

    await pumpScreen(tester);

    expect(find.text('Finish problem set'), findsNothing);

    await tapAndSettle(tester, find.byTooltip("Pull from this month's matrix"));

    expect(find.text('Finish problem set'), findsOneWidget);

    await unmountAndClose(tester);
  });

  testWidgets('adding a manual to-do and toggling it done', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Read chapter 4');
    await tapAndSettle(tester, find.text('Add'));

    expect(find.text('Read chapter 4'), findsOneWidget);

    final tile = find.ancestor(of: find.text('Read chapter 4'), matching: find.byType(ListTile));
    final checkbox = find.descendant(of: tile, matching: find.byType(Checkbox));
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);

    await tapAndSettle(tester, checkbox);

    expect(tester.widget<Checkbox>(checkbox).value, isTrue);
    final titleText = tester.widget<Text>(
      find.descendant(of: tile, matching: find.text('Read chapter 4')),
    );
    expect(titleText.style?.decoration, TextDecoration.lineThrough);

    await unmountAndClose(tester);
  });

  testWidgets('deleting a to-do removes it from the list', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Read chapter 4');
    await tapAndSettle(tester, find.text('Add'));

    expect(find.text('Read chapter 4'), findsOneWidget);

    await tapAndSettle(tester, find.byIcon(Icons.delete_outline));

    expect(find.text('Read chapter 4'), findsNothing);
    expect(find.textContaining('No to-dos yet'), findsOneWidget);

    await unmountAndClose(tester);
  });
}
