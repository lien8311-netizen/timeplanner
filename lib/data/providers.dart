import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'db/app_database.dart';
import 'repositories/subjects_repository.dart';
import 'repositories/goals_repository.dart';
import 'repositories/matrix_repository.dart';
import 'repositories/weekly_repository.dart';
import 'repositories/daily_repository.dart';
import 'repositories/study_stats_repository.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
SubjectsRepository subjectsRepository(Ref ref) =>
    SubjectsRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
GoalsRepository goalsRepository(Ref ref) => GoalsRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
MatrixRepository matrixRepository(Ref ref) =>
    MatrixRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
WeeklyRepository weeklyRepository(Ref ref) =>
    WeeklyRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
DailyRepository dailyRepository(Ref ref) => DailyRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
StudyStatsRepository studyStatsRepository(Ref ref) =>
    StudyStatsRepository(ref.watch(appDatabaseProvider));
