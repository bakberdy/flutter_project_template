import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// A flow of the session is closed.
///
/// - The sign-in flow of a re-sign-in closed without a sign-in: guest mode.
/// - The listener closed what a loaded user or a failed load called for: the
///   session is active again.
@lazySingleton
class CloseSessionFlowUseCase extends UseCase<SessionPhase, SessionPhase> {
  const CloseSessionFlowUseCase();

  /// Returns the phase after [phase].
  @override
  FutureEither<SessionPhase> call(SessionPhase phase) async => Right(
    switch (phase) {
      SessionReSigningIn(:final staleUserId) => SessionEndedSettling(
        staleUserId: staleUserId,
      ),
      SessionClosing(accountChange: != null) ||
      SessionStarting(
        load: != SessionUserLoad.pending,
      ) => const SessionActive(),
      _ => phase,
    },
  );
}
