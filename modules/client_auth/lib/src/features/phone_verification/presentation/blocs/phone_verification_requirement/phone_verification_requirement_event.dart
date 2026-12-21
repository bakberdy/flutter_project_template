part of 'phone_verification_requirement_bloc.dart';

@Freezed(copyWith: false)
sealed class PhoneVerificationRequirementEvent
    with _$PhoneVerificationRequirementEvent {
  /// An action that needs a verified phone was asked for.
  const factory PhoneVerificationRequirementEvent.requested() =
      PhoneVerificationRequested;

  /// The verification flow closed: [verified] tells whether it ended with a
  /// verified phone.
  const factory PhoneVerificationRequirementEvent.flowClosed({
    required bool verified,
  }) = PhoneVerificationFlowClosed;
}
