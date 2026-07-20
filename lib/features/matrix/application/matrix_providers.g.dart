// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matrix_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SelectedMatrixYear)
final selectedMatrixYearProvider = SelectedMatrixYearProvider._();

final class SelectedMatrixYearProvider
    extends $NotifierProvider<SelectedMatrixYear, int> {
  SelectedMatrixYearProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMatrixYearProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMatrixYearHash();

  @$internal
  @override
  SelectedMatrixYear create() => SelectedMatrixYear();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$selectedMatrixYearHash() =>
    r'31de8281829626af716e6675b5ed43f4d206294e';

abstract class _$SelectedMatrixYear extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedMatrixMonth)
final selectedMatrixMonthProvider = SelectedMatrixMonthProvider._();

final class SelectedMatrixMonthProvider
    extends $NotifierProvider<SelectedMatrixMonth, int> {
  SelectedMatrixMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMatrixMonthProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMatrixMonthHash();

  @$internal
  @override
  SelectedMatrixMonth create() => SelectedMatrixMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$selectedMatrixMonthHash() =>
    r'617e1f98590f5c8a156e1812d9e3d2e5efa9689e';

abstract class _$SelectedMatrixMonth extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
