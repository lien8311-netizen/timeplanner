import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/google_config.dart';

part 'google_auth_controller.g.dart';

/// Sign-in + Calendar-scope authorization state. `account == null` means
/// signed out. [authorized] tracks the calendar.readonly scope separately
/// from sign-in itself, per Google's incremental-authorization guidance —
/// a user can be signed in without having granted calendar access yet.
/// [authorization] caches the token obtained when [authorized] last became
/// true, so callers (the calendar day provider) don't need to re-request it
/// on every read. Equality/hashCode deliberately exclude [authorization]
/// and only compare account identity + [authorized] + [error] — the fields
/// that actually describe "does this state look different" — so a fresh
/// [copyWith] that leaves those unchanged doesn't count as a state change
/// to `ref.watch` and doesn't retrigger dependent providers.
class GoogleAuthState {
  const GoogleAuthState({this.account, this.authorized = false, this.error, this.authorization});

  final GoogleSignInAccount? account;
  final bool authorized;
  final String? error;
  final GoogleSignInClientAuthorization? authorization;

  bool get signedIn => account != null;

  GoogleAuthState copyWith({
    GoogleSignInAccount? account,
    bool? authorized,
    GoogleSignInClientAuthorization? authorization,
    String? error,
    bool clearError = false,
  }) {
    return GoogleAuthState(
      account: account ?? this.account,
      authorized: authorized ?? this.authorized,
      authorization: authorization ?? this.authorization,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoogleAuthState &&
          other.account?.id == account?.id &&
          other.authorized == authorized &&
          other.error == error);

  @override
  int get hashCode => Object.hash(account?.id, authorized, error);
}

@Riverpod(keepAlive: true)
class GoogleAuthController extends _$GoogleAuthController {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSub;

  @override
  GoogleAuthState build() {
    ref.onDispose(() => _authSub?.cancel());
    unawaited(_initialize());
    return const GoogleAuthState();
  }

  Future<void> _initialize() async {
    final signIn = GoogleSignIn.instance;
    try {
      await signIn.initialize(clientId: GoogleConfig.applePlatformClientId);
    } catch (e) {
      state = state.copyWith(error: 'Sign-in unavailable: $e');
      return;
    }
    _authSub = signIn.authenticationEvents.listen(
      _handleEvent,
      onError: (Object e) => state = state.copyWith(error: e.toString()),
    );
    await signIn.attemptLightweightAuthentication();
  }

  Future<void> _handleEvent(GoogleSignInAuthenticationEvent event) async {
    switch (event) {
      case GoogleSignInAuthenticationEventSignIn():
        final user = event.user;
        final authorization = await user.authorizationClient
            .authorizationForScopes(GoogleConfig.calendarScopes);
        state = GoogleAuthState(
          account: user,
          authorized: authorization != null,
          authorization: authorization,
        );
      case GoogleSignInAuthenticationEventSignOut():
        state = const GoogleAuthState();
    }
  }

  Future<void> signIn() async {
    state = state.copyWith(clearError: true);
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      state = state.copyWith(error: 'Sign-in is not supported on this platform.');
      return;
    }
    try {
      await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(error: e.description ?? e.code.toString());
      }
    }
  }

  /// Requests the calendar.readonly scope for the already-signed-in
  /// account. Must be called from a user interaction (a button tap), since
  /// it can show a Google consent UI.
  Future<void> requestCalendarAccess() async {
    final account = state.account;
    if (account == null) return;
    try {
      final authorization =
          await account.authorizationClient.authorizeScopes(GoogleConfig.calendarScopes);
      state = state.copyWith(authorized: true, authorization: authorization);
    } on GoogleSignInException catch (e) {
      state = state.copyWith(error: e.description ?? e.code.toString());
    }
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.disconnect();
    state = const GoogleAuthState();
  }
}
