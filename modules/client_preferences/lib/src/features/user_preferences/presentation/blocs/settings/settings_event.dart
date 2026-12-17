part of 'settings_bloc.dart';

@freezed
sealed class SettingsEvent with _$SettingsEvent {
  /// The screen opened or Retry was tapped.
  const factory SettingsEvent.started() = _Started;

  /// The non-personalized feed switch changed; true is personalized.
  const factory SettingsEvent.feedChanged({required bool personalized}) =
      _FeedChanged;

  /// A consent checkbox changed.
  const factory SettingsEvent.consentChanged({
    required ConsentKind kind,
    required bool granted,
  }) = _ConsentChanged;
}
