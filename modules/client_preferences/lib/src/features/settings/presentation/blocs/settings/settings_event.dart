part of 'settings_bloc.dart';

@freezed
sealed class SettingsEvent with _$SettingsEvent {
  /// The screen opened: the interface language is followed while it is open.
  const factory SettingsEvent.languageWatched() = _LanguageWatched;

  /// The screen opened, or the interface language changed.
  const factory SettingsEvent.started({required String languageCode}) =
      _Started;

  /// Retry after the consents failed to load.
  const factory SettingsEvent.retried({required String languageCode}) =
      _Retried;

  /// A consent checkbox changed.
  const factory SettingsEvent.consentChanged({
    required String code,
    required bool granted,
    required String languageCode,
  }) = _ConsentChanged;
}
