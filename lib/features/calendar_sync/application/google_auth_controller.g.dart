// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GoogleAuthController)
final googleAuthControllerProvider = GoogleAuthControllerProvider._();

final class GoogleAuthControllerProvider
    extends $NotifierProvider<GoogleAuthController, GoogleAuthState> {
  GoogleAuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleAuthControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleAuthControllerHash();

  @$internal
  @override
  GoogleAuthController create() => GoogleAuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleAuthState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleAuthState>(value),
    );
  }
}

String _$googleAuthControllerHash() =>
    r'bf9df9e549eb0c4e77f8b47644bcd0c84a9b8840';

abstract class _$GoogleAuthController extends $Notifier<GoogleAuthState> {
  GoogleAuthState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GoogleAuthState, GoogleAuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GoogleAuthState, GoogleAuthState>,
              GoogleAuthState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
