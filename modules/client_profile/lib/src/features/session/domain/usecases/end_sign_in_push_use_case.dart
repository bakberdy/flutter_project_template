import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The push of `/sign-in` ended: the person left it with Back, or a guard
/// refused it. The flow may still be on the root stack, so the phase only
/// records it and the app looks at the stack.
@lazySingleton
class EndSignInPushUseCase extends UseCase<void, NoParams> {
  EndSignInPushUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(NoParams params) async {
    final phase = _repository.phase;
    if (phase is! SessionReSigningIn || phase.pushEnded) {
      return const Right(null);
    }
    _repository.hold(
      SessionReSigningIn(staleUserId: phase.staleUserId, pushEnded: true),
    );
    return const Right(null);
  }
}
