import 'package:client_profile/src/features/current_user/domain/current_user_domain.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Keeps the restriction an API answer reported and says whether the user
/// has to load again for the app to show it.
@lazySingleton
class HoldAccountRestrictionUseCase {
  HoldAccountRestrictionUseCase(this._holder, this._watchUser);

  final AccountRestrictionHolder _holder;
  final WatchCurrentUserUseCase _watchUser;

  /// True when the user has to load again: a refused operation always
  /// switches the state; a restricted refresh does when a user is shown and
  /// no load is running (a running load already reads the restricted
  /// status). Nothing loads when the shown user has this restriction.
  bool call(AccountRestrictionReport report) {
    final restriction = AccountRestriction(
      status: report.banned ? UserStatus.banned : UserStatus.suspended,
      reason: report.statusReason,
      blockedUntil: report.blockedUntil,
    );
    _holder.hold(restriction);

    final state = _watchUser.current;
    final user = state.user;
    if (user?.restriction == restriction) return false;
    return report.blockedOperation || (user != null && !state.status.isLoading);
  }
}
