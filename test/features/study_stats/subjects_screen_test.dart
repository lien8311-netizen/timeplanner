import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/features/study_stats/presentation/subjects_screen.dart';

void main() {
  testWidgets('creating a subject shows it in the list', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: SubjectsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No subjects yet — add one to start tracking study time.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Organic Chemistry');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Organic Chemistry'), findsOneWidget);
    expect(find.text('No subjects yet — add one to start tracking study time.'), findsNothing);

    // Unmounting cancels the drift stream subscription; that cancellation
    // needs a real event-loop turn, not the fake clock testWidgets normally
    // runs on, so both steps have to happen inside runAsync or db.close()
    // deadlocks waiting on it.
    await tester.runAsync(() async {
      await tester.pumpWidget(const SizedBox());
      await db.close();
    });
  });
}
