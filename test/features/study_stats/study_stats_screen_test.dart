import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeplanner/data/db/app_database.dart';
import 'package:timeplanner/data/providers.dart';
import 'package:timeplanner/data/repositories/daily_repository.dart';
import 'package:timeplanner/data/repositories/subjects_repository.dart';
import 'package:timeplanner/features/study_stats/presentation/study_stats_screen.dart';

void main() {
  testWidgets('Day tab renders subject totals without throwing', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final subjects = SubjectsRepository(db);
    final daily = DailyRepository(db);

    final today = DateTime.now();
    final subjectId = await subjects.create(name: 'Calculus', colorArgb: 0xFFC96342);
    await daily.createFreeform(
      day: today,
      startMinute: 9 * 60,
      endMinute: 10 * 60 + 30,
      title: 'Problem set',
      subjectId: subjectId,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: StudyStatsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('1h 30m'), findsOneWidget);

    // Week/Month tabs must also build against the same data without fl_chart
    // choking on zero-section/zero-bar edge cases.
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.text('Calculus'), findsWidgets);

    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(find.text('Calculus'), findsWidgets);

    // Unmounting cancels the drift stream subscriptions the tabs opened;
    // that cancellation needs a real event-loop turn rather than testWidgets'
    // fake clock, so both steps must run inside runAsync or db.close() hangs.
    await tester.runAsync(() async {
      await tester.pumpWidget(const SizedBox());
      await db.close();
    });
  });

  testWidgets('empty state renders a placeholder instead of an empty chart', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: StudyStatsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No study time logged yet for this period.'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.pumpWidget(const SizedBox());
      await db.close();
    });
  });
}
