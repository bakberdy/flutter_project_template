part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorEvent with _$ProfileEditorEvent {
  /// The editor opened or Retry was tapped.
  const factory ProfileEditorEvent.started() = _Started;

  const factory ProfileEditorEvent.nameChanged(String name) = _NameChanged;

  /// "Save changes" was tapped.
  const factory ProfileEditorEvent.saved() = _Saved;
}
