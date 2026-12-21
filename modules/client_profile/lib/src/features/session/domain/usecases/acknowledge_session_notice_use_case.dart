import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

/// A notice of the session is over: the "You were signed out" popup was
/// closed (guest mode follows), or the deletion notice was opened or given up.
@lazySingleton
class AcknowledgeSessionNoticeUseCase {
  AcknowledgeSessionNoticeUseCase(this._repository);

  final SessionRepository _repository;

  void call() {
    switch (_repository.phase) {
      case SessionRevokedNotice(:final staleUserId):
        _repository.hold(SessionEndedSettling(staleUserId: staleUserId));
      case SessionDeletionNoticePending():
        _repository.hold(const SessionActive());
      case _:
        break;
    }
  }
}
