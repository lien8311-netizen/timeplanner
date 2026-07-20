import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';

part 'matrix_providers.g.dart';

/// Identifies a (year, month) pair being viewed on the matrix screen.
///
/// NOTE: the brief for this feature expected a shared `YearMonth` typedef and
/// `selectedYearProvider`/`selectedMonthProvider` to already exist in
/// `lib/features/goals/application/goals_providers.dart`. That feature folder
/// does not exist yet anywhere in this repo (checked at the commit this
/// worktree branched from), so this file defines its own local equivalents.
/// When the goals feature lands, these should be deleted in favor of the
/// shared ones.
typedef YearMonth = ({int year, int month});

/// `MatrixItem` is a drift-generated data class. riverpod_generator 4.0.4
/// throws `InvalidTypeException` when such a class is used as an
/// `@riverpod`-annotated function/getter's return type (confirmed with a
/// minimal reproduction — a real upstream incompatibility). So this is a
/// plain `StreamProvider.family`, not `@riverpod` codegen.
final matrixMonthProvider = StreamProvider.family<List<MatrixItem>, YearMonth>((ref, ym) {
  final repository = ref.watch(matrixRepositoryProvider);
  return repository.watchMonth(ym.year, ym.month);
});

@riverpod
class SelectedMatrixYear extends _$SelectedMatrixYear {
  @override
  int build() => DateTime.now().year;

  void set(int year) => state = year;
}

@riverpod
class SelectedMatrixMonth extends _$SelectedMatrixMonth {
  @override
  int build() => DateTime.now().month;

  void set(int month) => state = month;
}
