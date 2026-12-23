import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// `/sign-in` was on the root stack while the person signs in again: once it
/// is gone, the flow is closed.
@lazySingleton
class SeeSignInFlowUseCase extends UseCase<SessionPhase, SessionPhase> {
  const SeeSignInFlowUseCase();

  /// Returns the phase after [phase].
  @override
  FutureEither<SessionPhase> call(SessionPhase phase) async => Right(
    switch (phase) {
      SessionReSigningIn(:final staleUserId, :final pushEnded) =>
        SessionReSigningIn(
          staleUserId: staleUserId,
          flowSeen: true,
          pushEnded: pushEnded,
        ),
      _ => phase,
    },
  );
}
