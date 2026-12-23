part of 'session_bloc.dart';

/// The phase of the session, and how many times a report asked the user to
/// load again, so the listener runs each reload once.
@freezed
abstract class SessionState with _$SessionState {
  const factory SessionState({
    @Default(SessionActive()) SessionPhase phase,
    @Default(0) int userReloads,
  }) = _SessionState;
}
