// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_focus_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single day the Overview dashboard is "focused" on. Month and week
/// are derived from it (below) so the matrix/weekly/daily panels on the
/// overview screen always agree on which period they're showing, instead of
/// each keeping its own independent selector the way the standalone
/// per-feature screens do (goals' SelectedYear/SelectedMonth, matrix's
/// SelectedMatrixYear/SelectedMatrixMonth, weekly's SelectedWeek, daily's
/// SelectedDay) — those remain as-is for their own screens, which are free
/// to be browsed independently of the overview.

@ProviderFor(CurrentFocusDay)
final currentFocusDayProvider = CurrentFocusDayProvider._();

/// The single day the Overview dashboard is "focused" on. Month and week
/// are derived from it (below) so the matrix/weekly/daily panels on the
/// overview screen always agree on which period they're showing, instead of
/// each keeping its own independent selector the way the standalone
/// per-feature screens do (goals' SelectedYear/SelectedMonth, matrix's
/// SelectedMatrixYear/SelectedMatrixMonth, weekly's SelectedWeek, daily's
/// SelectedDay) — those remain as-is for their own screens, which are free
/// to be browsed independently of the overview.
final class CurrentFocusDayProvider
    extends $NotifierProvider<CurrentFocusDay, DateTime> {
  /// The single day the Overview dashboard is "focused" on. Month and week
  /// are derived from it (below) so the matrix/weekly/daily panels on the
  /// overview screen always agree on which period they're showing, instead of
  /// each keeping its own independent selector the way the standalone
  /// per-feature screens do (goals' SelectedYear/SelectedMonth, matrix's
  /// SelectedMatrixYear/SelectedMatrixMonth, weekly's SelectedWeek, daily's
  /// SelectedDay) — those remain as-is for their own screens, which are free
  /// to be browsed independently of the overview.
  CurrentFocusDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentFocusDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentFocusDayHash();

  @$internal
  @override
  CurrentFocusDay create() => CurrentFocusDay();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$currentFocusDayHash() => r'7b4af2682e4e543f41ab595ea756b837b283f830';

/// The single day the Overview dashboard is "focused" on. Month and week
/// are derived from it (below) so the matrix/weekly/daily panels on the
/// overview screen always agree on which period they're showing, instead of
/// each keeping its own independent selector the way the standalone
/// per-feature screens do (goals' SelectedYear/SelectedMonth, matrix's
/// SelectedMatrixYear/SelectedMatrixMonth, weekly's SelectedWeek, daily's
/// SelectedDay) — those remain as-is for their own screens, which are free
/// to be browsed independently of the overview.

abstract class _$CurrentFocusDay extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
