import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/google_config.dart';
import '../data/google_calendar_repository.dart';
import '../domain/google_calendar_event.dart';
import 'google_auth_controller.dart';

part 'google_calendar_providers.g.dart';

@Riverpod(keepAlive: true)
GoogleCalendarRepository googleCalendarRepository(Ref ref) => const GoogleCalendarRepository();

/// The signed-in user's Google Calendar events for [day] (date-only, local
/// midnight), split into timed vs. all-day. Empty (not an error) when the
/// user isn't signed in or hasn't granted calendar access yet.
///
/// kept alive (rather than the default auto-dispose) so paging back and
/// forth across days in the daily planner reuses already-fetched days
/// instead of re-hitting the Calendar API every time a day scrolls out of
/// view and back.
@Riverpod(keepAlive: true)
Future<GoogleCalendarDayEvents> googleCalendarDay(Ref ref, DateTime day) async {
  final auth = ref.watch(googleAuthControllerProvider);
  final account = auth.account;
  if (!auth.authorized || account == null) return GoogleCalendarDayEvents.empty;

  final authorization = auth.authorization ??
      await account.authorizationClient.authorizationForScopes(GoogleConfig.calendarScopes);
  if (authorization == null) return GoogleCalendarDayEvents.empty;

  return ref.watch(googleCalendarRepositoryProvider).fetchDay(authorization: authorization, day: day);
}
