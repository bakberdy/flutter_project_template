import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

/// The phase of the session: [current] now, and [call] for every later
/// change. The route guard's `sessionEnded` closure reads [current].
@lazySingleton
class WatchSessionPhaseUseCase {
  WatchSessionPhaseUseCase(this._repository);

  final SessionRepository _repository;

  /// The phase held now.
  SessionPhase get current => _repository.phase;

  /// Every change after the call.
  Stream<SessionPhase> call() => _repository.changes;
}
