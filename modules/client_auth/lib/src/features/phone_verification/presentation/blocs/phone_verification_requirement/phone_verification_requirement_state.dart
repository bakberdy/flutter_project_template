part of 'phone_verification_requirement_bloc.dart';

@freezed
sealed class PhoneVerificationRequirementState
    with _$PhoneVerificationRequirementState {
  const factory PhoneVerificationRequirementState({
    @Default(StateStatus.initial()) StateStatus status,

    /// How many requests were made: a request with the same answer as the
    /// last one is still a new state for the widget to react to.
    @Default(0) int requests,

    /// The answer to the last request; null before the first one and while
    /// the next runs.
    PhoneVerificationCheck? check,
  }) = _PhoneVerificationRequirementState;
}
