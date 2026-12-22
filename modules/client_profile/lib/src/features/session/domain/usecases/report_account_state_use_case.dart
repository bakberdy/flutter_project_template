import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// A report of the API layer with what is shown when it arrives.
class ReportAccountStateParams extends Equatable {
  const ReportAccountStateParams({
    required this.report,
    required this.userShown,
    required this.userLoading,
    this.shownRestriction,
  });

  final AccountStateReport report;

  /// Whether a user is shown.
  final bool userShown;

  /// Whether a load of the user runs.
  final bool userLoading;

  /// The restriction of the shown user.
  final AccountRestriction? shownRestriction;

  @override
  List<Object?> get props => [
    report,
    userShown,
    userLoading,
    shownRestriction,
  ];
}

/// What the API layer learned about the state of the account.
///
/// - A restriction (the `account_restriction` of a refresh, or a refused
///   operation of a restricted session) is kept in the
///   [AccountRestrictionRepository] and the user is asked to load again, so the
///   root resolver switches to the restricted state. No token is cleared.
/// - A pending deletion (the session was ended by the refresh) forgets the
///   held restriction and enters the deletion notice: the user loads as a
///   guest, who then sees the notice. It never opens while a user is signed
///   in: the route guard refuses it then.
@lazySingleton
class ReportAccountStateUseCase extends UseCase<int, ReportAccountStateParams> {
  ReportAccountStateUseCase(this._repository, this._restrictions);

  final SessionRepository _repository;
  final AccountRestrictionRepository _restrictions;

  /// Returns how many times the user must load again (0 or 1).
  @override
  FutureEither<int> call(ReportAccountStateParams params) async =>
      Right(_reloads(params));

  int _reloads(ReportAccountStateParams params) {
    final ReportAccountStateParams(
      :report,
      :userShown,
      :userLoading,
      :shownRestriction,
    ) = params;
    switch (report) {
      case AccountRestrictionReport():
        final restriction = AccountRestriction(
          status: report.banned ? UserStatus.banned : UserStatus.suspended,
          reason: report.statusReason,
          blockedUntil: report.blockedUntil,
        );
        _restrictions.hold(restriction);
        // A refused operation always switches the state; a restricted refresh
        // does when a user is shown and no load runs (a running load already
        // reads the restricted status). Nothing loads when the shown user has
        // this restriction.
        if (shownRestriction == restriction) return 0;
        return report.blockedOperation || (userShown && !userLoading) ? 1 : 0;
      case AccountDeletionPendingReport(:final dueOn):
        _restrictions.clear();
        _repository.hold(SessionDeletionNoticePending(dueOn: dueOn));
        return 0;
    }
  }
}
