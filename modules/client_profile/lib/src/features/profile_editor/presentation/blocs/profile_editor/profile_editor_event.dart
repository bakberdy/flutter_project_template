part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorEvent with _$ProfileEditorEvent {
  /// The editor opened or Retry was tapped; names in [languageCode].
  const factory ProfileEditorEvent.started({required String languageCode}) =
      _Started;

  const factory ProfileEditorEvent.nameChanged(String name) = _NameChanged;

  const factory ProfileEditorEvent.interestToggled({
    required String id,
    required bool selected,
  }) = _InterestToggled;

  const factory ProfileEditorEvent.languageToggled({
    required String code,
    required bool selected,
  }) = _LanguageToggled;

  const factory ProfileEditorEvent.cityChanged(String cityId) = _CityChanged;

  /// "Save changes" was tapped.
  const factory ProfileEditorEvent.saved() = _Saved;
}
