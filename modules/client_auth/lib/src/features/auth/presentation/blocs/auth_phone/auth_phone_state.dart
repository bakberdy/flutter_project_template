part of 'auth_phone_bloc.dart';

@freezed
sealed class AuthPhoneState with _$AuthPhoneState {
  const factory AuthPhoneState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The number of the last sent code.
    PhoneNumber? phone,

    /// The last sent code; a new value opens the code step.
    SmsCodeRequest? request,
  }) = _AuthPhoneState;
}
