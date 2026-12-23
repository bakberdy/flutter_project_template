import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The person's deletion request succeeded: a deletion ends the session on the
/// server, so the tokens go, the user saved on the device is emptied and the
/// deletion notice is pending. A token or a saved user that cannot be cleared
/// does not stop the notice.
@lazySingleton
class RequestAccountDeletionUseCase extends UseCase<SessionPhase, DateTime> {
  const RequestAccountDeletionUseCase(this._repository, this._users);

  final SessionRepository _repository;
  final UserRepository _users;

  /// Returns the next phase.
  @override
  FutureEither<SessionPhase> call(DateTime dueOn) async {
    await _repository.clearTokens();
    await _users.forgetSavedUser();
    return Right(SessionDeletionNoticePending(dueOn: dueOn));
  }
}
