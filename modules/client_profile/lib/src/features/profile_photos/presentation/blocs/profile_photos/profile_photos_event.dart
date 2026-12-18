part of 'profile_photos_bloc.dart';

@freezed
sealed class ProfilePhotosEvent with _$ProfilePhotosEvent {
  /// A photo source was chosen: pick, crop and upload.
  const factory ProfilePhotosEvent.changeRequested({
    required PhotoSource source,
    required String editorTitle,
  }) = _ChangeRequested;

  /// Upload progress, 0..1.
  const factory ProfilePhotosEvent.progressed(double progress) = _Progressed;

  /// "Remove photo".
  const factory ProfilePhotosEvent.removeRequested() = _RemoveRequested;

  /// "Open settings" in the photo-access state.
  const factory ProfilePhotosEvent.settingsRequested() = _SettingsRequested;
}
