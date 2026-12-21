part of 'registration_bloc.dart';

@freezed
sealed class RegistrationEvent with _$RegistrationEvent {
  /// Load the consents in [languageCode]: the flow opened or the interface
  /// language changed. A newer load wins over one still running.
  const factory RegistrationEvent.started({required String languageCode}) =
      _Started;

  /// Retry on the load error.
  const factory RegistrationEvent.retried({required String languageCode}) =
      _Retried;

  /// New document versions: load them and untick every consent.
  const factory RegistrationEvent.documentsChanged({
    required String languageCode,
  }) = _DocumentsChanged;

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
