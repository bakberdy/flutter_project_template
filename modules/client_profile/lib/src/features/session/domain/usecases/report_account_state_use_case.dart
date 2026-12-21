import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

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
class ReportAccountStateUseCase {
  ReportAccountStateUseCase(this._repository, this._restrictions);

  final SessionRepository _repository;
  final AccountRestrictionRepository _restrictions;

  /// [userShown] tells that a user is shown, [userLoading] that a load runs
  /// and [shownRestriction] is the restriction of the shown user. Returns how
  /// many times the user must load again (0 or 1).
  int call({
    required AccountStateReport report,
    required bool userShown,
    required bool userLoading,
    AccountRestriction? shownRestriction,
  }) {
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
