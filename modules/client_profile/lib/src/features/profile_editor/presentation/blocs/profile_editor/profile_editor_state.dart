part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorState with _$ProfileEditorState {
  const factory ProfileEditorState({
    /// Loading of the profile and the catalogs.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? loadFailure,

    /// The saved profile and the catalogs; null until loaded.
    ProfileEditorData? data,

    /// The values on screen; null until loaded.
    EditableProfile? draft,

    /// The save request.
    @Default(StateStatus.initial()) StateStatus saveStatus,
  }) = _ProfileEditorState;
  const ProfileEditorState._();

  /// The draft differs from the saved profile (a Dialog asks before leaving).
  bool get dirty {
    final data = this.data;
    final draft = this.draft;
    return data != null && draft != null && !draft.sameAs(data.profile);
  }

  /// The failure of the last save, if it failed.
  Failure? get saveFailure => switch (saveStatus) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };
}
