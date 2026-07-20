import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/study_stats_repository.dart';

/// Calendar-month key for [monthDurationsProvider].
typedef YearMonth = ({int year, int month});

/// Inclusive date range key for [dailyBreakdownProvider].
typedef DateRange = ({DateTime start, DateTime end});

// riverpod_generator 4.0.4 throws InvalidTypeException when a drift_dev
// data class (Subject) — or a plain class shaped like one (SubjectDuration) —
// is used as an @riverpod-annotated return type (confirmed via minimal
// reproduction, an upstream generator bug). These are declared as plain
// top-level StreamProviders instead of going through the generator.

final subjectsProvider = StreamProvider<List<Subject>>(
  (ref) => ref.watch(subjectsRepositoryProvider).watchAll(),
);

final dayDurationsProvider = StreamProvider.family<List<SubjectDuration>, DateTime>(
  (ref, day) => ref.watch(studyStatsRepositoryProvider).watchDay(day),
);

final weekDurationsProvider = StreamProvider.family<List<SubjectDuration>, DateTime>(
  (ref, weekStart) => ref.watch(studyStatsRepositoryProvider).watchWeek(weekStart),
);

final monthDurationsProvider = StreamProvider.family<List<SubjectDuration>, YearMonth>(
  (ref, ym) => ref.watch(studyStatsRepositoryProvider).watchMonth(ym.year, ym.month),
);

final dailyBreakdownProvider = StreamProvider.family<
    List<({DateTime date, int? subjectId, int totalMinutes})>, DateRange>(
  (ref, range) =>
      ref.watch(studyStatsRepositoryProvider).watchDailyBreakdown(range.start, range.end),
);
