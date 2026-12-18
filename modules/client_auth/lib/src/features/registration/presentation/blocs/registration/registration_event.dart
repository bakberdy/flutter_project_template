part of 'registration_bloc.dart';

@freezed
sealed class RegistrationEvent with _$RegistrationEvent {
  /// Load the consents in [languageCode]; also the retry and
  /// the reload. [resetConsents] unticks every consent (new document
  /// versions).
  const factory RegistrationEvent.started({
    required String languageCode,
    @Default(false) bool resetConsents,
  }) = _Started;

  /// The consent [id] was ticked or unticked.
  const factory RegistrationEvent.consentChanged({
    required String id,
    required bool granted,
  }) = _ConsentChanged;

  const factory RegistrationEvent.displayNameChanged(String displayName) =
      _DisplayNameChanged;

  /// Create the account.
  const factory RegistrationEvent.submitted() = _Submitted;
}
