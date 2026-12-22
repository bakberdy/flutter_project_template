import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The person signed in or registered.
///
/// - After an expired session the re-sign-in ends: the user loads again and
///   the flow closes onto the same screen; nothing resumes.
/// - Otherwise the session starts: the user loads, the flow closes and the
///   pending intent resumes.
/// - A second sign-in while one of them runs is ignored.
@lazySingleton
class StartSessionUseCase extends UseCase<void, NoParams> {
  StartSessionUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(NoParams params) async {
    switch (_repository.phase) {
      case SessionReSigningIn(:final staleUserId):
        _repository.hold(SessionClosing(staleUserId: staleUserId));
      case SessionClosing() || SessionStarting():
        break;
      case _:
        _repository.hold(const SessionStarting());
    }
    return const Right(null);
  }
}
