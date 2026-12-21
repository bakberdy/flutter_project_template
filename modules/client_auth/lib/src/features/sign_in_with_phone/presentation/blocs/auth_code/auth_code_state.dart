part of 'auth_code_bloc.dart';

@freezed
sealed class AuthCodeState with _$AuthCodeState {
  const factory AuthCodeState({
    required PhoneNumber phone,

    /// The code being entered; a resend replaces it.
    required SmsCodeRequest request,

    /// The code as typed: invalid with a refused code, and no longer
    /// enabled once the code cannot be used (a new one is needed).
    @Default(FieldState<String>(value: '')) FieldState<String> code,

    /// Verification of the entered code.
    @Default(StateStatus.initial()) StateStatus status,

    /// Sending a new code.
    @Default(StateStatus.initial()) StateStatus resendStatus,

    /// Continue: loads while the code is checked, disabled while a new code
    /// is sent, until the code is complete, and once the code is verified.
    @Default(ButtonStatus.disabled) ButtonStatus submitButton,

    /// "Send a new code": loads while it is sent, disabled while the code is
    /// checked and once it is verified.
    @Default(ButtonStatus.enabled) ButtonStatus resendButton,

    /// Set once the code is verified.
    SignInOutcome? outcome,
  }) = _AuthCodeState;
}
