part of 'phone_verification_phone_bloc.dart';

@freezed
sealed class PhoneVerificationPhoneEvent with _$PhoneVerificationPhoneEvent {
  /// Get a code for [phone].
  const factory PhoneVerificationPhoneEvent.submitted(PhoneNumber phone) =
      _Submitted;

  /// The number changed: the last error no longer applies.
  const factory PhoneVerificationPhoneEvent.edited() = _Edited;

  /// The code step was closed: the number can be submitted again.
  const factory PhoneVerificationPhoneEvent.codeStepClosed() = _CodeStepClosed;
}
