part of 'sign_in_bloc.dart';

@freezed
sealed class SignInEvent with _$SignInEvent {
  /// The screen opened: the providers this platform offers, and the country
  /// of the device [region] (its ISO code) in the number field.
  const factory SignInEvent.started({String? region}) = _Started;

  /// "Get code" for the number in the field.
  const factory SignInEvent.codeRequested() = _CodeRequested;

  /// Another [country] was picked: the last error no longer applies.
  const factory SignInEvent.countryChanged(DsCountry country) = _CountryChanged;

  /// The number now reads [text]: the last error no longer applies.
  const factory SignInEvent.numberChanged(String text) = _NumberChanged;

  /// The code step was closed: the number can be submitted again.
  const factory SignInEvent.codeStepClosed() = _CodeStepClosed;

  /// "Continue with" [provider].
  const factory SignInEvent.providerRequested(IdentityProvider provider) =
      _ProviderRequested;

  /// The route a sign-in outcome opened (the registration) is closed or
  /// replaced: the buttons are usable again.
  const factory SignInEvent.followUpClosed() = _FollowUpClosed;
}
