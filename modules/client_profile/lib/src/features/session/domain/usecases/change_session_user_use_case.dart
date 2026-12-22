import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// What [ChangeSessionUserUseCase] is told about the shown user.
class ChangeSessionUserParams extends Equatable {
  const ChangeSessionUserParams({
    required this.userId,
    required this.load,
    this.reloaded = false,
  });

  /// The user now, null for a guest.
  final String? userId;

  /// Where the load stands.
  final SessionUserLoad load;

  /// True for the answer to the load that the session's own phase asked for,
  /// which is the only one a starting or closing session waits for.
  final bool reloaded;

  @override
  List<Object?> get props => [userId, load, reloaded];
}

/// The shown user changed, or the load the session asked for ended.
///
/// - A session that ended forgets the stale user once the held user becomes a
///   guest or another user.
/// - A pending deletion notice waits for the guest to be loaded.
/// - A starting session knows whether a user loaded; a closing one whether it
///   is the same account.
@lazySingleton
class ChangeSessionUserUseCase extends UseCase<void, ChangeSessionUserParams> {
  ChangeSessionUserUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(ChangeSessionUserParams params) async {
    final ChangeSessionUserParams(:userId, :load, :reloaded) = params;
    final settled = load != SessionUserLoad.pending;
    switch (_repository.phase) {
      case SessionEndedSettling(:final staleUserId):
        if (userId == null || userId != staleUserId) {
          _repository.hold(const SessionActive());
        }
      case SessionDeletionNoticePending(:final dueOn, userSettled: false):
        if (load == SessionUserLoad.loaded && userId == null) {
          _repository.hold(
            SessionDeletionNoticePending(dueOn: dueOn, userSettled: true),
          );
        }
      case SessionStarting(load: SessionUserLoad.pending):
        if (reloaded && settled) {
          _repository.hold(
            SessionStarting(
              load: userId == null
                  ? SessionUserLoad.failed
                  : SessionUserLoad.loaded,
            ),
          );
        }
      case SessionClosing(:final staleUserId, accountChange: null):
        if (reloaded && settled) {
          _repository.hold(
            SessionClosing(
              staleUserId: staleUserId,
              accountChange: switch (userId) {
                null => SessionAccountChange.guest,
                final id when id == staleUserId => SessionAccountChange.same,
                _ => SessionAccountChange.another,
              },
            ),
          );
        }
      case _:
        break;
    }
    return const Right(null);
  }
}
