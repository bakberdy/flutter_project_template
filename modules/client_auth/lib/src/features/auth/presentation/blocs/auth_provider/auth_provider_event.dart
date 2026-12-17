part of 'auth_provider_bloc.dart';

@freezed
sealed class AuthProviderEvent with _$AuthProviderEvent {
  /// "Continue with Apple".
  const factory AuthProviderEvent.appleRequested() = _AppleRequested;

  /// "Continue with Google".
  const factory AuthProviderEvent.googleRequested() = _GoogleRequested;

  /// The route a sign-in outcome opened (the registration) is closed or
  /// replaced: the buttons are usable again.
  const factory AuthProviderEvent.followUpClosed() = _FollowUpClosed;
}
