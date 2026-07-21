import 'package:googleapis/calendar/v3.dart' as calendar;

import '../../../core/utils/date_utils.dart';

/// A Google Calendar event's occurrence on one specific local day, already
/// clipped to that day's [0, 1440) minute window. Read-only — sync is
/// one-way (Google -> this app) for now, so these never round-trip back to
/// Drift.
class GoogleCalendarEvent {
  const GoogleCalendarEvent({
    required this.id,
    required this.title,
    required this.allDay,
    this.startMinute = 0,
    this.endMinute = 1440,
  });

  final String id;
  final String title;
  final bool allDay;

  /// Minutes since local midnight on the requested day. Meaningless (fixed
  /// at 0/1440) when [allDay] is true.
  final int startMinute;
  final int endMinute;

  /// Maps a raw API [event] onto [day] (must be date-only, i.e. midnight
  /// local time). Returns null for cancelled events, events with no
  /// resolvable time, or timed events that don't actually overlap [day]
  /// once clipped (defensive — the caller's timeMin/timeMax query should
  /// already exclude these, but recurring/multi-day events can straddle the
  /// boundary oddly).
  static GoogleCalendarEvent? fromApiEvent(calendar.Event event, DateTime day) {
    if (event.status == 'cancelled') return null;
    final id = event.id;
    if (id == null) return null;
    final title = event.summary ?? '(No title)';

    final startDate = event.start?.date;
    final endDate = event.end?.date;
    if (startDate != null && endDate != null) {
      // All-day events are expressed as a [date, date) range with no time
      // component; treat as all-day if it covers this day at all.
      final coversDay = !day.isBefore(startDate) && day.isBefore(endDate);
      if (!coversDay) return null;
      return GoogleCalendarEvent(id: id, title: title, allDay: true);
    }

    final startTime = event.start?.dateTime?.toLocal();
    final endTime = event.end?.dateTime?.toLocal();
    if (startTime == null || endTime == null) return null;

    final dayStart = dateOnly(day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    if (!endTime.isAfter(dayStart) || !startTime.isBefore(dayEnd)) return null;

    final clippedStart = startTime.isBefore(dayStart) ? dayStart : startTime;
    final clippedEnd = endTime.isAfter(dayEnd) ? dayEnd : endTime;
    final startMinute = clippedStart.difference(dayStart).inMinutes;
    final endMinute = clippedEnd.difference(dayStart).inMinutes;
    if (endMinute <= startMinute) return null;

    return GoogleCalendarEvent(
      id: id,
      title: title,
      allDay: false,
      startMinute: startMinute,
      endMinute: endMinute,
    );
  }
}

/// All of a day's Google Calendar events, split by [GoogleCalendarEvent.allDay]
/// so the UI can render them in two different places (a chip row vs. the
/// hour grid) without re-partitioning on every build.
class GoogleCalendarDayEvents {
  const GoogleCalendarDayEvents({required this.timed, required this.allDayTitles});

  static const empty = GoogleCalendarDayEvents(timed: [], allDayTitles: []);

  final List<GoogleCalendarEvent> timed;
  final List<String> allDayTitles;
}
