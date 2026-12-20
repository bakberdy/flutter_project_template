part of 'sign_in_bloc.dart';

@freezed
sealed class SignInState with _$SignInState {
  const factory SignInState({
    /// The SMS code request.
    @Default(StateStatus.initial()) StateStatus codeStatus,

    /// The number of the last sent code.
    PhoneNumber? phone,

    /// The last sent code; a new value opens the code step.
    SmsCodeRequest? request,

    /// The provider sign-in.
    @Default(StateStatus.initial()) StateStatus providerStatus,

    /// Set once a provider sign-in succeeded.
    SignInOutcome? outcome,

    /// "Get code".
    @Default(ButtonStatus.enabled) ButtonStatus getCodeButton,

    /// The "Continue with" button of each provider this platform offers.
    @Default(<IdentityProvider, ButtonStatus>{})
    Map<IdentityProvider, ButtonStatus> providerButtons,
  }) = _SignInState;
}
