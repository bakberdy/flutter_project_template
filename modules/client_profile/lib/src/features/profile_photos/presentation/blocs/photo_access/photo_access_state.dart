part of 'photo_access_bloc.dart';

@freezed
sealed class PhotoAccessState with _$PhotoAccessState {
  const factory PhotoAccessState({
    /// An error is a failure to open the settings.
    @Default(StateStatus.initial()) StateStatus status,

    /// "Open settings"; loading while they open.
    @Default(ButtonStatus.enabled) ButtonStatus settingsButton,
  }) = _PhotoAccessState;
}
