import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

/// The person answered the "Sign in" dialog of an expired session: "Sign in"
/// opens the sign-in flow over the same screen, "Not now" (or dismissing the
/// dialog) ends in guest mode.
@lazySingleton
class AnswerSessionPromptUseCase {
  AnswerSessionPromptUseCase(this._repository);

  final SessionRepository _repository;

  void call({required bool signIn}) {
    final phase = _repository.phase;
    if (phase is! SessionExpiredPrompt) return;
    _repository.hold(
      signIn
          ? SessionReSigningIn(staleUserId: phase.staleUserId)
          : SessionEndedSettling(staleUserId: phase.staleUserId),
    );
  }
}
