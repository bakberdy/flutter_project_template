part of 'sessions_bloc.dart';

@freezed
sealed class SessionsState with _$SessionsState {
  const factory SessionsState({
    @Default(SessionList()) SessionList sessions,

    /// The list's load. An error keeps its failure while Retry runs.
    @Default(StateStatus.initial()) StateStatus listStatus,

    /// The failure of the last revoke, shown once.
    Failure? transientActionFailure,

    /// This device's own session was revoked: the user is signed out.
    @Default(false) bool signedOutThisDevice,

    /// Retry on the load error.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// The revoke action of each row.
    @Default(ButtonStatus.enabled) ButtonStatus revokeButton,

    /// "Sign out all other devices".
    @Default(ButtonStatus.disabled) ButtonStatus revokeOthersButton,

    /// The confirm button of the confirmation sheet.
    @Default(ButtonStatus.enabled) ButtonStatus confirmButton,
  }) = _SessionsState;
}
