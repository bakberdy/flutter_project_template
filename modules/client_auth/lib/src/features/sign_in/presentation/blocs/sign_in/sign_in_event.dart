part of 'sign_in_bloc.dart';

@freezed
sealed class SignInEvent with _$SignInEvent {
  /// The screen opened: the providers this platform offers.
  const factory SignInEvent.started() = _Started;

  /// "Get code" for [phone].
  const factory SignInEvent.codeRequested(PhoneNumber phone) = _CodeRequested;

  /// The number changed: the last error no longer applies.
  const factory SignInEvent.phoneEdited() = _PhoneEdited;

  /// The code step was closed: the number can be submitted again.
  const factory SignInEvent.codeStepClosed() = _CodeStepClosed;

  /// "Continue with" [provider].
  const factory SignInEvent.providerRequested(IdentityProvider provider) =
      _ProviderRequested;

  /// The route a sign-in outcome opened (the registration) is closed or
  /// replaced: the buttons are usable again.
  const factory SignInEvent.followUpClosed() = _FollowUpClosed;
}
