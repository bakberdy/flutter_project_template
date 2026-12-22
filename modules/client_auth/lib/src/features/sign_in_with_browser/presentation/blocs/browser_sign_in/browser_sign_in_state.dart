part of 'browser_sign_in_bloc.dart';

@freezed
sealed class BrowserSignInState with _$BrowserSignInState {
  const factory BrowserSignInState({
    /// The sign-in in the browser.
    @Default(StateStatus.initial()) StateStatus status,

    /// "Sign in".
    @Default(ButtonStatus.enabled) ButtonStatus signInButton,

    /// "Create account".
    @Default(ButtonStatus.enabled) ButtonStatus registerButton,
  }) = _BrowserSignInState;
}
