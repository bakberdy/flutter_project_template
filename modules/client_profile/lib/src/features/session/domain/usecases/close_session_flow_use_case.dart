import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

/// A flow of the session is closed.
///
/// - The sign-in flow of a re-sign-in closed without a sign-in: guest mode.
/// - The listener closed what a loaded user or a failed load called for: the
///   session is active again.
@lazySingleton
class CloseSessionFlowUseCase {
  CloseSessionFlowUseCase(this._repository);

  final SessionRepository _repository;

  void call() {
    switch (_repository.phase) {
      case SessionReSigningIn(:final staleUserId):
        _repository.hold(SessionEndedSettling(staleUserId: staleUserId));
      case SessionClosing(accountChange: != null):
      case SessionStarting(load: != SessionUserLoad.pending):
        _repository.hold(const SessionActive());
      case _:
        break;
    }
  }
}
