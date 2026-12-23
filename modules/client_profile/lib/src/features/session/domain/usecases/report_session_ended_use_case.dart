import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// The end of the session with what is shown when it is reported.
class ReportSessionEndedParams extends Equatable {
  const ReportSessionEndedParams({
    required this.phase,
    required this.reason,
    required this.userId,
    required this.canShow,
    this.guestKnown = false,
  });

  final SessionPhase phase;

  final SessionEndReason reason;

  /// The shown user, null for a guest.
  final String? userId;

  /// Whether a screen can show the prompt.
  final bool canShow;

  /// Whether the app already knows that nobody is signed in.
  final bool guestKnown;

  @override
  List<Object?> get props => [phase, reason, userId, canShow, guestKnown];
}

/// What the API layer reports when the session ended: when a screen of the
/// stale user is there to keep, the session enters the prompt of the reason.
///
/// - An expired session asks the person to sign in again; a revoked one tells
///   them they were signed out.
/// - A guest, a session whose screen is gone, or one that is still starting
///   shows nothing: the user loads again as a guest. A guest the app already
///   knows loads nothing.
/// - Nothing changes while the session has already ended or a deletion notice
///   is pending: only one prompt is open at a time.
@lazySingleton
class ReportSessionEndedUseCase
    extends UseCase<SessionReportAnswer, ReportSessionEndedParams> {
  const ReportSessionEndedUseCase();

  @override
  FutureEither<SessionReportAnswer> call(
    ReportSessionEndedParams params,
  ) async => Right(_answer(params));

  SessionReportAnswer _answer(ReportSessionEndedParams params) {
    final ReportSessionEndedParams(
      :phase,
      :reason,
      :userId,
      :canShow,
      :guestKnown,
    ) = params;
    if (guestKnown ||
        phase.sessionEnded ||
        phase is SessionDeletionNoticePending) {
      return (phase: phase, reloads: 0);
    }
    if (userId == null || !canShow || phase is SessionStarting) {
      return (phase: phase, reloads: 1);
    }
    return (
      phase: switch (reason) {
        SessionEndReason.expired => SessionExpiredPrompt(staleUserId: userId),
        SessionEndReason.revoked => SessionRevokedNotice(staleUserId: userId),
      },
      reloads: 0,
    );
  }
}
