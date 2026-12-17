part of 'sessions_bloc.dart';

@freezed
sealed class SessionsState with _$SessionsState {
  const factory SessionsState({
    @Default(<DeviceSession>[]) List<DeviceSession> sessions,
    @Default(StateStatus.initial()) StateStatus listStatus,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? listFailure,

    /// The failure of the last revoke, shown once.
    Failure? transientActionFailure,
    String? revokingSessionId,
    @Default(false) bool revokingOthers,

    /// This device's own session was revoked: the user is signed out
    /// (Story 101.5).
    @Default(false) bool signedOutThisDevice,
  }) = _SessionsState;

  const SessionsState._();

  /// The other devices; none means the empty state and no "sign out all".
  List<DeviceSession> get others => [
    for (final session in sessions)
      if (!session.isCurrent) session,
  ];

  /// An action runs: every revoke control is inert.
  bool get busy => revokingOthers || revokingSessionId != null;
}
