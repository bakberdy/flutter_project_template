part of 'phone_verification_phone_bloc.dart';

@freezed
sealed class PhoneVerificationPhoneEvent with _$PhoneVerificationPhoneEvent {
  /// The screen opened: the country of the device [region] (its ISO code)
  /// in the number field.
  const factory PhoneVerificationPhoneEvent.started({String? region}) =
      _Started;

  /// Get a code for the number in the field.
  const factory PhoneVerificationPhoneEvent.submitted() = _Submitted;

  /// Another [country] was picked: the last error no longer applies.
  const factory PhoneVerificationPhoneEvent.countryChanged(DsCountry country) =
      _CountryChanged;

  /// The number now reads [text]: the last error no longer applies.
  const factory PhoneVerificationPhoneEvent.numberChanged(String text) =
      _NumberChanged;

  /// The code step was closed: the number can be submitted again.
  const factory PhoneVerificationPhoneEvent.codeStepClosed() = _CodeStepClosed;
}
