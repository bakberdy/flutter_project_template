part of 'change_sign_in_detail_bloc.dart';

@freezed
sealed class ChangeSignInDetailState with _$ChangeSignInDetailState {
  const factory ChangeSignInDetailState({
    /// The change in the browser; success once the page reported it.
    @Default(StateStatus.initial()) StateStatus status,

    /// "Continue in browser", loading while the browser is open.
    @Default(ButtonStatus.enabled) ButtonStatus continueButton,
  }) = _ChangeSignInDetailState;
}
