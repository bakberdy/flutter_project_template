part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorEvent with _$ProfileEditorEvent {
  /// The editor opened.
  const factory ProfileEditorEvent.started() = _Started;

  /// The editor's page is gone, and what was typed there goes with it.
  const factory ProfileEditorEvent.closed() = _Closed;

  /// Retry after the profile failed to load.
  const factory ProfileEditorEvent.retried() = _Retried;

  const factory ProfileEditorEvent.nameChanged(String name) = _NameChanged;

  /// "Save changes" was tapped.
  const factory ProfileEditorEvent.saved() = _Saved;
}
