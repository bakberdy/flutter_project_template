part of 'profile_photos_bloc.dart';

@freezed
sealed class ProfilePhotosEvent with _$ProfilePhotosEvent {
  /// "Change photo" (or a tap with no photo): pick, crop and upload.
  const factory ProfilePhotosEvent.changeRequested({
    required PhotoKind kind,
    required String editorTitle,
  }) = _ChangeRequested;

  /// Upload progress, 0..1.
  const factory ProfilePhotosEvent.progressed(double progress) = _Progressed;

  /// "Remove photo"; [mediaId] is the photo being removed, for "Undo".
  const factory ProfilePhotosEvent.removeRequested({
    required PhotoKind kind,
    required String? mediaId,
  }) = _RemoveRequested;

  /// "Undo" while the removal Snackbar is open.
  const factory ProfilePhotosEvent.undoRequested({
    required PhotoKind kind,
    required String mediaId,
  }) = _UndoRequested;

  /// "Save" in the description Dialog.
  const factory ProfilePhotosEvent.describeRequested({
    required String mediaId,
    required String text,
  }) = _DescribeRequested;

  /// "Open settings" in the photo-access state.
  const factory ProfilePhotosEvent.settingsRequested() = _SettingsRequested;
}
