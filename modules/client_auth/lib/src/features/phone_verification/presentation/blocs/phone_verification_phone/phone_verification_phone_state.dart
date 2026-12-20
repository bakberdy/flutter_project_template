part of 'phone_verification_phone_bloc.dart';

@freezed
sealed class PhoneVerificationPhoneState with _$PhoneVerificationPhoneState {
  const factory PhoneVerificationPhoneState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The number of the last sent code.
    PhoneNumber? phone,

    /// The last sent code; a new value opens the code step.
    SmsCodeRequest? request,

    /// The phone is verified already: the flow ends, no code was sent.
    @Default(false) bool alreadyVerified,
  }) = _PhoneVerificationPhoneState;
}
