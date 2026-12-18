part of 'phone_verification_code_bloc.dart';

@freezed
sealed class PhoneVerificationCodeEvent with _$PhoneVerificationCodeEvent {
  /// Verify the full [code].
  const factory PhoneVerificationCodeEvent.submitted(String code) = _Submitted;

  /// The code changed: the last verification error no longer applies.
  const factory PhoneVerificationCodeEvent.edited() = _Edited;

  /// Send a new code to the same number.
  const factory PhoneVerificationCodeEvent.resendRequested() = _ResendRequested;

  /// The link confirmation closed without ending the flow.
  const factory PhoneVerificationCodeEvent.linkStepClosed() = _LinkStepClosed;
}
