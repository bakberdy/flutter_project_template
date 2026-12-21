part of 'phone_verification_phone_bloc.dart';

@freezed
sealed class PhoneVerificationPhoneState with _$PhoneVerificationPhoneState {
  const factory PhoneVerificationPhoneState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The country of the number field.
    @Default(DsCountry.fallback) DsCountry country,

    /// The number as typed; invalid with the failure of a refused number.
    @Default(FieldState<String>(value: '')) FieldState<String> number,

    /// The number of the last request.
    PhoneNumber? phone,

    /// What the last request did: a code was sent (the code step opens) or
    /// the phone is verified already (the flow ends).
    PhoneCodeRequestOutcome? outcome,

    /// "Get code": loads while it is sent, disabled while the code step is
    /// open.
    @Default(ButtonStatus.enabled) ButtonStatus getCodeButton,
  }) = _PhoneVerificationPhoneState;
}
