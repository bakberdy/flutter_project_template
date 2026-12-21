import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

/// The push of `/sign-in` ended: the person left it with Back, or a guard
/// refused it. The flow may still be on the root stack, so the phase only
/// records it and the app looks at the stack.
@lazySingleton
class EndSignInPushUseCase {
  EndSignInPushUseCase(this._repository);

  final SessionRepository _repository;

  void call() {
    final phase = _repository.phase;
    if (phase is! SessionReSigningIn || phase.pushEnded) return;
    _repository.hold(
      SessionReSigningIn(staleUserId: phase.staleUserId, pushEnded: true),
    );
  }
}
