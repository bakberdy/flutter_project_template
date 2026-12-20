part of 'settings_bloc.dart';

@freezed
sealed class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load. While it loads the error stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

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
