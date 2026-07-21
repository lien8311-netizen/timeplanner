import 'package:googleapis/calendar/v3.dart' as calendar;

/// Google Sign-In / Calendar API configuration.
///
/// To turn on Calendar sync you need an OAuth 2.0 client per platform, from
/// a Google Cloud project with the Calendar API enabled
/// (console.cloud.google.com > APIs & Services). Registered under project
/// matone-503102:
///
///  - Android: create an "Android" OAuth client scoped to this app's
///    package name (com.timeplanner.timeplanner) and your debug/release
///    SHA-1 fingerprints (`keytool -list -v -keystore <path>` against the
///    signing keystore). No value needs to be set below for Android — the
///    plugin ignores `clientId` entirely there and resolves the matching
///    client from the Cloud project by package name + SHA-1 instead.
///  - iOS + macOS: both platforms share bundle ID com.timeplanner.timeplanner
///    (see ios/Runner and macos/Runner/Configs/AppInfo.xcconfig), so a
///    single "iOS" OAuth client type (Google Cloud reuses that type for
///    macOS too — there's no separate "macOS" option) covers both. Its
///    Client ID goes in [applePlatformClientId] below, and the matching
///    reversed-client-id URL scheme must be set in both
///    ios/Runner/Info.plist and macos/Runner/Info.plist.
class GoogleConfig {
  const GoogleConfig._();

  static const String applePlatformClientId =
      '1014660007515-2g6ddsg25ekfmri5tgn25tl7rumdpebk.apps.googleusercontent.com';

  static const List<String> calendarScopes = [
    calendar.CalendarApi.calendarReadonlyScope,
  ];
}
