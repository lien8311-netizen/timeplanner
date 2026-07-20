import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../../core/utils/date_utils.dart';

class SubjectDuration {
  const SubjectDuration({required this.subjectId, required this.totalMinutes});
  final int? subjectId;
  final int totalMinutes;
}

/// Aggregation queries backing the daily/weekly/monthly study-time-by-subject
/// charts. All durations are computed in SQL (SUM/GROUP BY) rather than
/// summed in Dart, so this stays fast as time-block history grows.
class StudyStatsRepository {
  StudyStatsRepository(this._db);
  final AppDatabase _db;

  Stream<List<SubjectDuration>> watchSubjectDurations(DateTime start, DateTime end) {
    final from = dateOnly(start);
    final to = dateOnly(end);
    final durationExpr = (_db.timeBlocks.endMinute - _db.timeBlocks.startMinute).sum();

    final query = _db.selectOnly(_db.timeBlocks)
      ..addColumns([_db.timeBlocks.subjectId, durationExpr])
      ..where(_db.timeBlocks.date.isBetweenValues(from, to))
      ..groupBy([_db.timeBlocks.subjectId]);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) => SubjectDuration(
                  subjectId: row.read(_db.timeBlocks.subjectId),
                  totalMinutes: row.read(durationExpr) ?? 0,
                ),
              )
              .toList(),
        );
  }

  Stream<List<SubjectDuration>> watchDay(DateTime day) =>
      watchSubjectDurations(dateOnly(day), dateOnly(day));

  Stream<List<SubjectDuration>> watchWeek(DateTime weekStart) {
    final start = startOfWeek(weekStart);
    return watchSubjectDurations(start, endOfWeek(start));
  }

  Stream<List<SubjectDuration>> watchMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return watchSubjectDurations(start, end);
  }

  /// Per-day totals within a range, per subject — feeds the stacked bar
  /// chart (x-axis: day, stack: subject).
  Stream<List<({DateTime date, int? subjectId, int totalMinutes})>> watchDailyBreakdown(
    DateTime start,
    DateTime end,
  ) {
    final from = dateOnly(start);
    final to = dateOnly(end);
    final durationExpr = (_db.timeBlocks.endMinute - _db.timeBlocks.startMinute).sum();

    final query = _db.selectOnly(_db.timeBlocks)
      ..addColumns([_db.timeBlocks.date, _db.timeBlocks.subjectId, durationExpr])
      ..where(_db.timeBlocks.date.isBetweenValues(from, to))
      ..groupBy([_db.timeBlocks.date, _db.timeBlocks.subjectId]);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) => (
                  date: row.read(_db.timeBlocks.date)!,
                  subjectId: row.read(_db.timeBlocks.subjectId),
                  totalMinutes: row.read(durationExpr) ?? 0,
                ),
              )
              .toList(),
        );
  }
}
