import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// What [ChangeSessionUserUseCase] is told about the shown user.
class ChangeSessionUserParams extends Equatable {
  const ChangeSessionUserParams({
    required this.phase,
    required this.userId,
    required this.load,
    this.reloaded = false,
  });

  final SessionPhase phase;

  /// The user now, null for a guest.
  final String? userId;

  /// Where the load stands.
  final SessionUserLoad load;

  /// True for the answer to the load that the session's own phase asked for,
  /// which is the only one a starting or closing session waits for.
  final bool reloaded;

  @override
  List<Object?> get props => [phase, userId, load, reloaded];
}

/// The shown user changed, or the load the session asked for ended.
///
/// - A session that ended forgets the stale user once the shown user becomes a
///   guest or another user.
/// - A pending deletion notice waits for the guest to be loaded.
/// - A starting session knows whether a user loaded; a closing one whether it
///   is the same account.
@lazySingleton
class ChangeSessionUserUseCase
    extends UseCase<SessionPhase, ChangeSessionUserParams> {
  const ChangeSessionUserUseCase();

  /// Returns the next phase.
  @override
  FutureEither<SessionPhase> call(ChangeSessionUserParams params) async =>
      Right(_next(params));

  SessionPhase _next(ChangeSessionUserParams params) {
    final ChangeSessionUserParams(:phase, :userId, :load, :reloaded) = params;
    final answered = reloaded && load != SessionUserLoad.pending;
    switch (phase) {
      case SessionEndedSettling(:final staleUserId):
        if (userId == staleUserId) return phase;
        return const SessionActive();
      case SessionDeletionNoticePending(:final dueOn, userSettled: false):
        if (load != SessionUserLoad.loaded || userId != null) return phase;
        return SessionDeletionNoticePending(dueOn: dueOn, userSettled: true);
      case SessionStarting(load: SessionUserLoad.pending):
        if (!answered) return phase;
        return SessionStarting(
          load: userId == null
              ? SessionUserLoad.failed
              : SessionUserLoad.loaded,
        );
      case SessionClosing(:final staleUserId, accountChange: null):
        if (!answered) return phase;
        return SessionClosing(
          staleUserId: staleUserId,
          accountChange: switch (userId) {
            null => SessionAccountChange.guest,
            final id when id == staleUserId => SessionAccountChange.same,
            _ => SessionAccountChange.another,
          },
        );
      case _:
        return phase;
    }
  }
}
