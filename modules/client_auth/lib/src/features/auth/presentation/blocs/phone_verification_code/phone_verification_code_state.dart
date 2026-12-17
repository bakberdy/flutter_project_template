part of 'phone_verification_code_bloc.dart';

@freezed
sealed class PhoneVerificationCodeState with _$PhoneVerificationCodeState {
  const factory PhoneVerificationCodeState({
    required PhoneNumber phone,

    /// The code being entered; a resend replaces it.
    required SmsCodeRequest request,

    /// Verification of the entered code.
    @Default(StateStatus.initial()) StateStatus status,

    /// Sending a new code.
    @Default(StateStatus.initial()) StateStatus resendStatus,

    /// Set once the code is verified.
    PhoneVerificationOutcome? outcome,
  }) = _PhoneVerificationCodeState;
}
