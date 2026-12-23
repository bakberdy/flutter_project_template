import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The person answered the "Sign in" dialog of an expired session: "Sign in"
/// opens the sign-in flow over the same screen, "Not now" (or dismissing the
/// dialog) ends in guest mode.
@lazySingleton
class AnswerSessionPromptUseCase
    extends UseCase<SessionPhase, ({SessionPhase phase, bool signIn})> {
  const AnswerSessionPromptUseCase();

  /// `signIn` is true for "Sign in", false for "Not now". Returns the next
  /// phase.
  @override
  FutureEither<SessionPhase> call(
    ({SessionPhase phase, bool signIn}) params,
  ) async => Right(switch (params.phase) {
    SessionExpiredPrompt(:final staleUserId) =>
      params.signIn
          ? SessionReSigningIn(staleUserId: staleUserId)
          : SessionEndedSettling(staleUserId: staleUserId),
    final phase => phase,
  });
}
