import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// A report of the API layer with what is shown when it arrives.
class ReportAccountStateParams extends Equatable {
  const ReportAccountStateParams({
    required this.phase,
    required this.report,
    required this.userShown,
    required this.userLoading,
    this.shownRestriction,
  });

  final SessionPhase phase;

  final AccountStateReport report;

  /// Whether a user is shown.
  final bool userShown;

  /// Whether a load of the user runs.
  final bool userLoading;

  /// The restriction of the shown user.
  final AccountRestriction? shownRestriction;

  @override
  List<Object?> get props => [
    phase,
    report,
    userShown,
    userLoading,
    shownRestriction,
  ];
}

/// What the API layer learned about the state of the account.
///
/// - A restriction (the `account_restriction` of a refresh, or a refused
///   operation of a restricted session): the user is asked to load again, so
///   the root resolver switches to the restricted state. No token is cleared.
/// - A pending deletion (the session was ended by the refresh) enters the
///   deletion notice: the user loads as a guest, who then sees the notice. It
///   never opens while a user is signed in: the route guard refuses it then.
@lazySingleton
class ReportAccountStateUseCase
    extends UseCase<SessionReportAnswer, ReportAccountStateParams> {
  const ReportAccountStateUseCase();

  @override
  FutureEither<SessionReportAnswer> call(
    ReportAccountStateParams params,
  ) async => Right(_answer(params));

  SessionReportAnswer _answer(ReportAccountStateParams params) {
    final ReportAccountStateParams(
      :phase,
      :report,
      :userShown,
      :userLoading,
      :shownRestriction,
    ) = params;
    switch (report) {
      case AccountRestrictionReport():
        // A refused operation always switches the state; a restricted refresh
        // does when a user is shown and no load runs (a running load already
        // reads the restricted status). Nothing loads when the shown user has
        // this restriction.
        final known = shownRestriction == AccountRestriction.reported(report);
        final reloads =
            !known && (report.blockedOperation || (userShown && !userLoading));
        return (phase: phase, reloads: reloads ? 1 : 0);
      case AccountDeletionPendingReport(:final dueOn):
        return (phase: SessionDeletionNoticePending(dueOn: dueOn), reloads: 0);
    }
  }
}
