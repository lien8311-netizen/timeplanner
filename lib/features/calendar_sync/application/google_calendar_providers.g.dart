// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(googleCalendarRepository)
final googleCalendarRepositoryProvider = GoogleCalendarRepositoryProvider._();

final class GoogleCalendarRepositoryProvider
    extends
        $FunctionalProvider<
          GoogleCalendarRepository,
          GoogleCalendarRepository,
          GoogleCalendarRepository
        >
    with $Provider<GoogleCalendarRepository> {
  GoogleCalendarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleCalendarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleCalendarRepositoryHash();

  @$internal
  @override
  $ProviderElement<GoogleCalendarRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GoogleCalendarRepository create(Ref ref) {
    return googleCalendarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleCalendarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleCalendarRepository>(value),
    );
  }
}

String _$googleCalendarRepositoryHash() =>
    r'5a1f1037256059b9f70222d71cd94869da4192b1';

/// The signed-in user's Google Calendar events for [day] (date-only, local
/// midnight), split into timed vs. all-day. Empty (not an error) when the
/// user isn't signed in or hasn't granted calendar access yet.
///
/// kept alive (rather than the default auto-dispose) so paging back and
/// forth across days in the daily planner reuses already-fetched days
/// instead of re-hitting the Calendar API every time a day scrolls out of
/// view and back.

@ProviderFor(googleCalendarDay)
final googleCalendarDayProvider = GoogleCalendarDayFamily._();

/// The signed-in user's Google Calendar events for [day] (date-only, local
/// midnight), split into timed vs. all-day. Empty (not an error) when the
/// user isn't signed in or hasn't granted calendar access yet.
///
/// kept alive (rather than the default auto-dispose) so paging back and
/// forth across days in the daily planner reuses already-fetched days
/// instead of re-hitting the Calendar API every time a day scrolls out of
/// view and back.

final class GoogleCalendarDayProvider
    extends
        $FunctionalProvider<
          AsyncValue<GoogleCalendarDayEvents>,
          GoogleCalendarDayEvents,
          FutureOr<GoogleCalendarDayEvents>
        >
    with
        $FutureModifier<GoogleCalendarDayEvents>,
        $FutureProvider<GoogleCalendarDayEvents> {
  /// The signed-in user's Google Calendar events for [day] (date-only, local
  /// midnight), split into timed vs. all-day. Empty (not an error) when the
  /// user isn't signed in or hasn't granted calendar access yet.
  ///
  /// kept alive (rather than the default auto-dispose) so paging back and
  /// forth across days in the daily planner reuses already-fetched days
  /// instead of re-hitting the Calendar API every time a day scrolls out of
  /// view and back.
  GoogleCalendarDayProvider._({
    required GoogleCalendarDayFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'googleCalendarDayProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$googleCalendarDayHash();

  @override
  String toString() {
    return r'googleCalendarDayProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GoogleCalendarDayEvents> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GoogleCalendarDayEvents> create(Ref ref) {
    final argument = this.argument as DateTime;
    return googleCalendarDay(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GoogleCalendarDayProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$googleCalendarDayHash() => r'd6161c447f5b3696b5f962d1585af5291a976275';

/// The signed-in user's Google Calendar events for [day] (date-only, local
/// midnight), split into timed vs. all-day. Empty (not an error) when the
/// user isn't signed in or hasn't granted calendar access yet.
///
/// kept alive (rather than the default auto-dispose) so paging back and
/// forth across days in the daily planner reuses already-fetched days
/// instead of re-hitting the Calendar API every time a day scrolls out of
/// view and back.

final class GoogleCalendarDayFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<GoogleCalendarDayEvents>, DateTime> {
  GoogleCalendarDayFamily._()
    : super(
        retry: null,
        name: r'googleCalendarDayProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The signed-in user's Google Calendar events for [day] (date-only, local
  /// midnight), split into timed vs. all-day. Empty (not an error) when the
  /// user isn't signed in or hasn't granted calendar access yet.
  ///
  /// kept alive (rather than the default auto-dispose) so paging back and
  /// forth across days in the daily planner reuses already-fetched days
  /// instead of re-hitting the Calendar API every time a day scrolls out of
  /// view and back.

  GoogleCalendarDayProvider call(DateTime day) =>
      GoogleCalendarDayProvider._(argument: day, from: this);

  @override
  String toString() => r'googleCalendarDayProvider';
}
