import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The phase of the session: [current] now, and [connect] for every later
/// change. The route guard's `sessionEnded` closure reads [current].
@lazySingleton
class WatchSessionPhaseUseCase
    implements ObservableUseCase<SessionPhase, NoParams> {
  WatchSessionPhaseUseCase(this._repository);

  final SessionRepository _repository;

  /// The phase held now, for what cannot wait: the route guard and the first
  /// state of a Bloc.
  SessionPhase get current => _repository.phase;

  /// Every change after the call.
  @override
  StreamEither<SessionPhase> connect(NoParams params) =>
      _repository.changes.map<Either<Failure, SessionPhase>>(Right.new);

  // The listener's cancel releases the repository's stream.
  @override
  Future<void> disconnect() async {}
}
