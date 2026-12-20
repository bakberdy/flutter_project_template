part of 'profile_editor_bloc.dart';

@freezed
sealed class ProfileEditorState with _$ProfileEditorState {
  const factory ProfileEditorState({
    /// The screen: loading the profile, or the last failure of the load or
    /// of the save.
    @Default(StateStatus.initial()) StateStatus status,

    /// The saved profile; null until loaded.
    EditableProfile? saved,

    /// The values on screen; null until loaded.
    EditableProfile? draft,

    /// The display name field; its failure is a rejected name.
    @Default(FieldState<String>(value: '')) FieldState<String> name,

    /// The screen can be left without asking: nothing changed, or the
    /// change is being saved.
    @Default(true) bool leaveFreely,

    /// Retry after a failed load. While it loads the error stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// "Done": enabled while the draft differs from the saved profile.
    @Default(ButtonStatus.disabled) ButtonStatus saveButton,
  }) = _ProfileEditorState;
}
