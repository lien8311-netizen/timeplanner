import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;

import '../../../core/config/google_config.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/google_calendar_event.dart';

/// Fetches one day's worth of events from the signed-in user's primary
/// Google Calendar. Mirrors the shape of the Drift-backed repositories
/// under lib/data/repositories/ (a plain class the application layer's
/// providers delegate to) even though this one calls a remote API instead
/// of a local database.
class GoogleCalendarRepository {
  const GoogleCalendarRepository();

  Future<GoogleCalendarDayEvents> fetchDay({
    required GoogleSignInClientAuthorization authorization,
    required DateTime day,
  }) async {
    final client = authorization.authClient(scopes: GoogleConfig.calendarScopes);
    try {
      final api = calendar.CalendarApi(client);
      final dayStart = dateOnly(day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      final result = await api.events.list(
        'primary',
        timeMin: dayStart.toUtc(),
        timeMax: dayEnd.toUtc(),
        singleEvents: true,
        orderBy: 'startTime',
      );

      final timed = <GoogleCalendarEvent>[];
      final allDayTitles = <String>[];
      for (final event in result.items ?? const <calendar.Event>[]) {
        final mapped = GoogleCalendarEvent.fromApiEvent(event, dayStart);
        if (mapped == null) continue;
        if (mapped.allDay) {
          allDayTitles.add(mapped.title);
        } else {
          timed.add(mapped);
        }
      }
      return GoogleCalendarDayEvents(timed: timed, allDayTitles: allDayTitles);
    } finally {
      client.close();
    }
  }
}
