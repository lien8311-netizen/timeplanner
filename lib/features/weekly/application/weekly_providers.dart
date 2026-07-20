import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';

part 'weekly_providers.g.dart';

@riverpod
class SelectedWeek extends _$SelectedWeek {
  @override
  DateTime build() => startOfWeek(DateTime.now());

  void set(DateTime week) => state = startOfWeek(week);
}

/// Plain StreamProvider, not @riverpod-annotated: riverpod_generator 4.0.4
/// throws InvalidTypeException when a drift-generated data class (WeeklyTodo)
/// is used as an @riverpod function's return type. Confirmed upstream
/// incompatibility — see the goals feature's provider file for the same
/// workaround applied to matrix items.
final weeklyTodosForWeekProvider = StreamProvider.family<List<WeeklyTodo>, DateTime>(
  (ref, weekStart) => ref.watch(weeklyRepositoryProvider).watchWeek(weekStart),
);
