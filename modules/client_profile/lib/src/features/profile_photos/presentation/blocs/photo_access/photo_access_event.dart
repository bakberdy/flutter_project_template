part of 'photo_access_bloc.dart';

@freezed
sealed class PhotoAccessEvent with _$PhotoAccessEvent {
  /// "Open settings" was pressed.
  const factory PhotoAccessEvent.settingsPressed() = _SettingsPressed;
}
