part of 'auth_phone_bloc.dart';

@freezed
sealed class AuthPhoneEvent with _$AuthPhoneEvent {
  /// Get code for [phone].
  const factory AuthPhoneEvent.submitted(PhoneNumber phone) = _Submitted;

  /// The number changed: the last error no longer applies.
  const factory AuthPhoneEvent.edited() = _Edited;

  /// The code step was closed: the number can be submitted again.
  const factory AuthPhoneEvent.codeStepClosed() = _CodeStepClosed;
}
