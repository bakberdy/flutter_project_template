part of 'browser_sign_in_bloc.dart';

@freezed
sealed class BrowserSignInEvent with _$BrowserSignInEvent {
  /// "Sign in" or "Create account" was pressed.
  const factory BrowserSignInEvent.requested(SignInMode mode) = _Requested;
}
