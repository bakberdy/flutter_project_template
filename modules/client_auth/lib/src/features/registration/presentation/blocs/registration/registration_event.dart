part of 'registration_bloc.dart';

@freezed
sealed class RegistrationEvent with _$RegistrationEvent {
  /// Load the documents and catalogs in [languageCode]; also the retry and
  /// the reload. [resetConsents] unticks C1 and C5 (new document
  /// versions).
  const factory RegistrationEvent.started({
    required String languageCode,
    @Default(false) bool resetConsents,
  }) = _Started;

  /// The mandatory consent C1 was ticked or unticked.
  const factory RegistrationEvent.c1Changed({required bool granted}) =
      _C1Changed;

  /// The optional marketing consent C5 was ticked or unticked.
  const factory RegistrationEvent.c5Changed({required bool granted}) =
      _C5Changed;

  const factory RegistrationEvent.dateOfBirthChanged(DateTime? dateOfBirth) =
      _DateOfBirthChanged;

  const factory RegistrationEvent.displayNameChanged(String displayName) =
      _DisplayNameChanged;

  const factory RegistrationEvent.interestToggled({
    required String id,
    required bool selected,
  }) = _InterestToggled;

  const factory RegistrationEvent.cityChanged(String cityId) = _CityChanged;

  /// Create the account.
  const factory RegistrationEvent.submitted() = _Submitted;
}
