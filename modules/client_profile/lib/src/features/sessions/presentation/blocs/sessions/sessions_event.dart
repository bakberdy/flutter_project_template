part of 'sessions_bloc.dart';

@freezed
sealed class SessionsEvent with _$SessionsEvent {
  /// The screen opened.
  const factory SessionsEvent.started() = _Started;

  /// Pull to refresh.
  const factory SessionsEvent.refreshed() = _Refreshed;

  /// Retry on the load error.
  const factory SessionsEvent.retried() = _Retried;

  /// A confirmed revoke of one session; the current one signs this device
  /// out.
  const factory SessionsEvent.sessionRevokeRequested(String sessionId) =
      _SessionRevokeRequested;

  /// A confirmed "Sign out all other devices".
  const factory SessionsEvent.revokeOthersRequested() = _RevokeOthersRequested;

  /// The failure of the last action was shown.
  const factory SessionsEvent.transientFailureAcknowledged() =
      _TransientFailureAcknowledged;
}
