import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The person's deletion request succeeded: a deletion ends the session on the
/// server, so the tokens go and the deletion notice is pending. A token that
/// cannot be cleared does not stop the notice.
@lazySingleton
class RequestAccountDeletionUseCase extends UseCase<void, DateTime> {
  RequestAccountDeletionUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(DateTime dueOn) async {
    await _repository.clearTokens();
    _repository.hold(SessionDeletionNoticePending(dueOn: dueOn));
    return const Right(null);
  }
}
