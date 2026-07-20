// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';

@ProviderFor(subjectsRepository)
final subjectsRepositoryProvider = SubjectsRepositoryProvider._();

final class SubjectsRepositoryProvider
    extends
        $FunctionalProvider<
          SubjectsRepository,
          SubjectsRepository,
          SubjectsRepository
        >
    with $Provider<SubjectsRepository> {
  SubjectsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subjectsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subjectsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SubjectsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubjectsRepository create(Ref ref) {
    return subjectsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubjectsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubjectsRepository>(value),
    );
  }
}

String _$subjectsRepositoryHash() =>
    r'664870ddc6796022a2dfb8f59ae4129cd851acc8';

@ProviderFor(goalsRepository)
final goalsRepositoryProvider = GoalsRepositoryProvider._();

final class GoalsRepositoryProvider
    extends
        $FunctionalProvider<GoalsRepository, GoalsRepository, GoalsRepository>
    with $Provider<GoalsRepository> {
  GoalsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsRepositoryHash();

  @$internal
  @override
  $ProviderElement<GoalsRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoalsRepository create(Ref ref) {
    return goalsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalsRepository>(value),
    );
  }
}

String _$goalsRepositoryHash() => r'1ac7a86e20147c7320068f53a602e4327bc19f78';

@ProviderFor(matrixRepository)
final matrixRepositoryProvider = MatrixRepositoryProvider._();

final class MatrixRepositoryProvider
    extends
        $FunctionalProvider<
          MatrixRepository,
          MatrixRepository,
          MatrixRepository
        >
    with $Provider<MatrixRepository> {
  MatrixRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'matrixRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$matrixRepositoryHash();

  @$internal
  @override
  $ProviderElement<MatrixRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MatrixRepository create(Ref ref) {
    return matrixRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MatrixRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MatrixRepository>(value),
    );
  }
}

String _$matrixRepositoryHash() => r'09d3c0aff55089f8dda5520b6f0333eb3885c913';

@ProviderFor(weeklyRepository)
final weeklyRepositoryProvider = WeeklyRepositoryProvider._();

final class WeeklyRepositoryProvider
    extends
        $FunctionalProvider<
          WeeklyRepository,
          WeeklyRepository,
          WeeklyRepository
        >
    with $Provider<WeeklyRepository> {
  WeeklyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weeklyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weeklyRepositoryHash();

  @$internal
  @override
  $ProviderElement<WeeklyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeeklyRepository create(Ref ref) {
    return weeklyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeeklyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeeklyRepository>(value),
    );
  }
}

String _$weeklyRepositoryHash() => r'55849bd44d8867a10be4a76b2bac17f6c7492f08';

@ProviderFor(dailyRepository)
final dailyRepositoryProvider = DailyRepositoryProvider._();

final class DailyRepositoryProvider
    extends
        $FunctionalProvider<DailyRepository, DailyRepository, DailyRepository>
    with $Provider<DailyRepository> {
  DailyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyRepositoryHash();

  @$internal
  @override
  $ProviderElement<DailyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DailyRepository create(Ref ref) {
    return dailyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DailyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DailyRepository>(value),
    );
  }
}

String _$dailyRepositoryHash() => r'459da79e0d03c95d982c858b8731fa917dcbd731';

@ProviderFor(studyStatsRepository)
final studyStatsRepositoryProvider = StudyStatsRepositoryProvider._();

final class StudyStatsRepositoryProvider
    extends
        $FunctionalProvider<
          StudyStatsRepository,
          StudyStatsRepository,
          StudyStatsRepository
        >
    with $Provider<StudyStatsRepository> {
  StudyStatsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studyStatsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studyStatsRepositoryHash();

  @$internal
  @override
  $ProviderElement<StudyStatsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StudyStatsRepository create(Ref ref) {
    return studyStatsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StudyStatsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StudyStatsRepository>(value),
    );
  }
}

String _$studyStatsRepositoryHash() =>
    r'42995b8e86d324963c8843a3ebaab851eda443ec';
