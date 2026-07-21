import 'package:googleapis/calendar/v3.dart' as calendar;

/// Google Sign-In / Calendar API configuration.
///
/// To turn on Calendar sync you need an OAuth 2.0 client per platform, from
/// a Google Cloud project with the Calendar API enabled
/// (console.cloud.google.com > APIs & Services):
///
///  - Android: create an "Android" OAuth client scoped to this app's
///    package name (com.timeplanner.timeplanner) and your debug/release
///    SHA-1 fingerprints (`./gradlew signingReport` prints both). No value
///    needs to be set below for Android — the plugin resolves the matching
///    client automatically from the Cloud project at runtime.
///  - macOS: create an "iOS" OAuth client (macOS reuses that type) with
///    bundle ID com.timeplanner.timeplanner, then set [macosClientId] below
///    to its Client ID, and set the matching reversed-client-id URL scheme
///    in macos/Runner/Info.plist (see the CFBundleURLTypes placeholder
///    already there — replace REPLACE_WITH_REVERSED_CLIENT_ID).
///
/// Until [macosClientId] is set, sign-in on macOS fails with a clear
/// [GoogleSignInException] rather than silently misbehaving; other
/// platforms are unaffected.
class GoogleConfig {
  const GoogleConfig._();

  static const String? macosClientId = null;

  static const List<String> calendarScopes = [
    calendar.CalendarApi.calendarReadonlyScope,
  ];
}
