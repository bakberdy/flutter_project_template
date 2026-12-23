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

    /// Which opening of the editor this is: a load or save of an earlier one
    /// leaves the fields of this one alone.
    @Default(0) int opening,

    /// How many pages of the editor are there: two for a moment when it opens
    /// again while the earlier page still closes.
    @Default(0) int pages,

    /// How many saves went through while the Profile tab is there.
    @Default(0) int saves,
  }) = _ProfileEditorState;
}
