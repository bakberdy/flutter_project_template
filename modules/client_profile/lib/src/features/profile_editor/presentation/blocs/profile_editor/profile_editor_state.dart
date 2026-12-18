part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorState with _$ProfileEditorState {
  const factory ProfileEditorState({
    /// Loading of the profile.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? loadFailure,

    /// The saved profile; null until loaded.
    EditableProfile? saved,

    /// The values on screen; null until loaded.
    EditableProfile? draft,

    /// The save request.
    @Default(StateStatus.initial()) StateStatus saveStatus,
  }) = _ProfileEditorState;
  const ProfileEditorState._();

  /// The draft differs from the saved profile (a Dialog asks before leaving).
  bool get dirty {
    final saved = this.saved;
    final draft = this.draft;
    return saved != null && draft != null && draft != saved;
  }

  /// The failure of the last save, if it failed.
  Failure? get saveFailure => switch (saveStatus) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };
}
