import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// A notice of the session is over: the "You were signed out" popup was
/// closed (guest mode follows), or the deletion notice was opened or given up.
@lazySingleton
class AcknowledgeSessionNoticeUseCase
    extends UseCase<SessionPhase, SessionPhase> {
  const AcknowledgeSessionNoticeUseCase();

  /// Returns the phase after [phase].
  @override
  FutureEither<SessionPhase> call(SessionPhase phase) async => Right(
    switch (phase) {
      SessionRevokedNotice(:final staleUserId) => SessionEndedSettling(
        staleUserId: staleUserId,
      ),
      SessionDeletionNoticePending() => const SessionActive(),
      _ => phase,
    },
  );
}
