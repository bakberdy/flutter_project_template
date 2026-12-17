part of 'phone_verification_link_bloc.dart';

@freezed
sealed class PhoneVerificationLinkEvent with _$PhoneVerificationLinkEvent {
  /// "Link and sign in".
  const factory PhoneVerificationLinkEvent.confirmed() = _Confirmed;
}
