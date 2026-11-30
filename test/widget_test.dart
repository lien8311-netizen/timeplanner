import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/features/goals/presentation/yearly_goals_screen.dart';

void main() {
  testWidgets('yearly goals: empty state, then create shows up in the list', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: YearlyGoalsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No yearly goals yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Learn Flutter');

    // Drift's live queries notify listeners (and cancel subscriptions on
    // dispose) through a real zero-duration Timer. flutter_test's default
    // FakeAsync zone never fires that Timer unless the fake clock is
    // advanced past it, so the tap that writes to the db needs to happen
    // inside tester.runAsync (a real, unfaked zone) before pumping.
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('Learn Flutter'), findsOneWidget);
    expect(find.textContaining('No yearly goals yet'), findsNothing);

    // Same Timer wrinkle applies to disposing the live query's stream
    // subscription on unmount: pump with a non-zero duration (a bare pump()
    // never advances the fake clock) so the cancel-timer fires before the
    // db is closed underneath it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });

  testWidgets('yearly goals: deleting a goal removes it and restores the empty state',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: YearlyGoalsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Learn Flutter');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('Learn Flutter'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.delete_outline));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('Learn Flutter'), findsNothing);
    expect(find.textContaining('No yearly goals yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await db.close();
  });
}
