part of 'phone_verification_link_bloc.dart';

@freezed
sealed class PhoneVerificationLinkState with _$PhoneVerificationLinkState {
  const factory PhoneVerificationLinkState({
    required PhoneLinkRequired link,
    @Default(StateStatus.initial()) StateStatus status,

    /// "Link and sign in": loads while it runs, disabled once linked.
    @Default(ButtonStatus.enabled) ButtonStatus confirmButton,

    /// Cancel: disabled while the link runs and once it is done.
    @Default(ButtonStatus.enabled) ButtonStatus cancelButton,
  }) = _PhoneVerificationLinkState;
}
