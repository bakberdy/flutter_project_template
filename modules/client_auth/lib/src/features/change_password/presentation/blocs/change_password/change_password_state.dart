part of 'change_password_bloc.dart';

@freezed
sealed class ChangePasswordState with _$ChangePasswordState {
  const factory ChangePasswordState({
    /// The change in the browser; success once the page reported it.
    @Default(StateStatus.initial()) StateStatus status,

    /// "Continue in browser", loading while the browser is open.
    @Default(ButtonStatus.enabled) ButtonStatus continueButton,
  }) = _ChangePasswordState;
}
