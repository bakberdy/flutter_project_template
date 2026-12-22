import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The end of the session with what is shown when it is reported.
class ReportSessionEndedParams extends Equatable {
  const ReportSessionEndedParams({
    required this.reason,
    required this.userId,
    required this.canShow,
  });

  final SessionEndReason reason;

  /// The shown user, null for a guest.
  final String? userId;

  /// Whether a screen can show the prompt.
  final bool canShow;

  @override
  List<Object?> get props => [reason, userId, canShow];
}

/// What the API layer reports when the session ended: the held restriction is
/// forgotten and, when a screen of the stale user is there to keep, the
/// session enters the prompt of the reason.
///
/// - An expired session asks the person to sign in again; a revoked one tells
///   them they were signed out.
/// - A guest, a session whose screen is gone, or one that is still starting
///   shows nothing: the user loads again as a guest.
/// - Nothing changes while the session has already ended or a deletion notice
///   is pending: only one prompt is open at a time.
@lazySingleton
class ReportSessionEndedUseCase extends UseCase<int, ReportSessionEndedParams> {
  ReportSessionEndedUseCase(this._repository, this._restrictions);

  final SessionRepository _repository;
  final AccountRestrictionRepository _restrictions;

  /// Returns how many times the user must load again (0 or 1).
  @override
  FutureEither<int> call(ReportSessionEndedParams params) async =>
      Right(_reloads(params));

  int _reloads(ReportSessionEndedParams params) {
    final ReportSessionEndedParams(:reason, :userId, :canShow) = params;
    _restrictions.clear();
    final phase = _repository.phase;
    if (phase.sessionEnded || phase is SessionDeletionNoticePending) return 0;
    if (userId == null || !canShow || phase is SessionStarting) return 1;
    _repository.hold(switch (reason) {
      SessionEndReason.expired => SessionExpiredPrompt(staleUserId: userId),
      SessionEndReason.revoked => SessionRevokedNotice(staleUserId: userId),
    });
    return 0;
  }
}
