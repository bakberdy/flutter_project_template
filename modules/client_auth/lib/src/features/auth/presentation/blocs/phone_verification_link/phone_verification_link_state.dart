part of 'phone_verification_link_bloc.dart';

@freezed
sealed class PhoneVerificationLinkState with _$PhoneVerificationLinkState {
  const factory PhoneVerificationLinkState({
    required PhoneLinkRequired link,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _PhoneVerificationLinkState;
}
