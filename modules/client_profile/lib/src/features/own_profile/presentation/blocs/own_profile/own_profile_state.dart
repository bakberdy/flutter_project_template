part of 'own_profile_bloc.dart';

@freezed
sealed class OwnProfileState with _$OwnProfileState {
  const factory OwnProfileState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The last profile loaded. A failed refresh keeps it on screen.
    OwnProfile? profile,

    /// Retry after a failure, and pull to refresh. While it loads the last
    /// [status] stays, so a failure stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,
  }) = _OwnProfileState;
}
