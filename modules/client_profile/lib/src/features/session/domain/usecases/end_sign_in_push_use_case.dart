import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The push of `/sign-in` ended: the person left it with Back, or a guard
/// refused it. The flow may still be on the root stack, so the phase only
/// records it and the app looks at the stack.
@lazySingleton
class EndSignInPushUseCase extends UseCase<SessionPhase, SessionPhase> {
  const EndSignInPushUseCase();

  /// Returns the phase after [phase].
  @override
  FutureEither<SessionPhase> call(SessionPhase phase) async => Right(
    switch (phase) {
      SessionReSigningIn(:final staleUserId, :final flowSeen) =>
        SessionReSigningIn(
          staleUserId: staleUserId,
          flowSeen: flowSeen,
          pushEnded: true,
        ),
      _ => phase,
    },
  );
}
