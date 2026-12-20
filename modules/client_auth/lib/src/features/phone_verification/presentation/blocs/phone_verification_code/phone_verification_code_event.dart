part of 'phone_verification_code_bloc.dart';

@freezed
sealed class PhoneVerificationCodeEvent with _$PhoneVerificationCodeEvent {
  /// Verify the code in the field, when it can be sent.
  const factory PhoneVerificationCodeEvent.submitted() = _Submitted;

  /// The code now reads [text]: the last verification error no longer
  /// applies.
  const factory PhoneVerificationCodeEvent.codeChanged(String text) =
      _CodeChanged;

  /// Send a new code to the same number.
  const factory PhoneVerificationCodeEvent.resendRequested() = _ResendRequested;

  /// The link confirmation closed without ending the flow.
  const factory PhoneVerificationCodeEvent.linkStepClosed() = _LinkStepClosed;
}
