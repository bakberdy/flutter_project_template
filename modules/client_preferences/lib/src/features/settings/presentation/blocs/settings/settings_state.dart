part of 'settings_bloc.dart';

@freezed
sealed class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? loadFailure,

    /// The consents shown; null until loaded.
    List<Consent>? consents,

    /// The codes of the consents being saved (their checkboxes are inert).
    @Default(<String>{}) Set<String> saving,

    /// The last failed save; [failureSerial] tells a new one from the same.
    Failure? saveFailure,
    @Default(0) int failureSerial,

    /// The interface language the user chose; null is "system default".
    String? languageCode,
  }) = _SettingsState;
}
