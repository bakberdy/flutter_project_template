import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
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
class StartSessionUseCase extends UseCase<SessionPhase, SessionPhase> {
  const StartSessionUseCase();

  /// Returns the phase after [phase].
  @override
  FutureEither<SessionPhase> call(SessionPhase phase) async => Right(
    switch (phase) {
      SessionReSigningIn(:final staleUserId) => SessionClosing(
        staleUserId: staleUserId,
      ),
      SessionClosing() || SessionStarting() => phase,
      _ => const SessionStarting(),
    },
  );
}
