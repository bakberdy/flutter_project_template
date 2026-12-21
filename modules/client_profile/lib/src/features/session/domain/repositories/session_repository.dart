import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Holds the phase of the session in memory, so that the use cases, the
/// `SessionBloc` and the route guard read the same one. Holding a phase cannot
/// fail: it returns `Right`.
abstract interface class SessionRepository {
  /// The phase held now.
  abstract final SessionPhase phase;

  /// Every later change of [phase]; an equal phase is not emitted again.
  abstract final Stream<SessionPhase> changes;

  /// Replaces the held phase.
  Either<Failure, Unit> hold(SessionPhase phase);

  /// Removes the tokens of this device. The session is already ended on the
  /// server.
  FutureEither<void> clearTokens();
}
