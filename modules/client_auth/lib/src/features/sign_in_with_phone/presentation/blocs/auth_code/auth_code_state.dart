part of 'auth_code_bloc.dart';

@freezed
sealed class AuthCodeState with _$AuthCodeState {
  const factory AuthCodeState({
    required PhoneNumber phone,

    /// The code being entered; a resend replaces it.
    required SmsCodeRequest request,

    /// Verification of the entered code.
    @Default(StateStatus.initial()) StateStatus status,

    /// Sending a new code.
    @Default(StateStatus.initial()) StateStatus resendStatus,

    /// Set once the code is verified.
    SignInOutcome? outcome,
  }) = _AuthCodeState;
}
