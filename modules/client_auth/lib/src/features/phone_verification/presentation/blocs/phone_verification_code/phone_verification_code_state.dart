part of 'phone_verification_code_bloc.dart';

@freezed
sealed class PhoneVerificationCodeState with _$PhoneVerificationCodeState {
  const factory PhoneVerificationCodeState({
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

    /// How the flow goes on: set once the code is verified, or when a new
    /// code finds the phone verified already.
    PhoneVerificationOutcome? outcome,

    /// Continue: loads while the code is checked, disabled while a new code
    /// is sent, until the code is complete, and while the flow goes on.
    @Default(ButtonStatus.disabled) ButtonStatus submitButton,

    /// "Send a new code": loads while it is sent, disabled while the code is
    /// checked and while the flow goes on.
    @Default(ButtonStatus.enabled) ButtonStatus resendButton,
  }) = _PhoneVerificationCodeState;
}
