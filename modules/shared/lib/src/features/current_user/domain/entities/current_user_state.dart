import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';

part 'current_user_state.freezed.dart';

/// The signed-in user as the app knows it, and where its last load stands.
///
/// [status] is initial until the first load, loading while one runs, success
/// once it is known (a null [user] is a guest) and error when the last load
/// failed; [user] then keeps the last known value.
///
/// It also keeps the history the root stack needs: [lastSettledWasGuest],
/// [accountChanges] and [lastFailure]. `UserBloc` moves it on through
/// [loading], [loaded], [failed] and [signedOut].
@freezed
sealed class CurrentUserState with _$CurrentUserState {
  const factory CurrentUserState({
    User? user,
    @Default(StateStatus.initial()) StateStatus status,

    /// Whether the last load that ended found a guest. A reload then keeps
    /// the guest's screens; a first load or a load after an error does not.
    @Default(false) bool lastSettledWasGuest,

    /// Counts the times one user was replaced by another directly, so that
    /// nothing of the previous account stays mounted.
    @Default(0) int accountChanges,

    /// The failure of the last load while no later load succeeded; it stays
    /// on screen while a retry runs.
    Failure? lastFailure,

    /// The last restriction the API layer reported for this session: the
    /// account answer carries the status only.
    AccountRestriction? restriction,

    /// Counts the loads that started, so a caller can tell when its own has
    /// ended.
    @Default(0) int loads,
  }) = _CurrentUserState;

  const CurrentUserState._();

  /// A load started.
  CurrentUserState loading() =>
      copyWith(status: const StateStatus.loading(), loads: loads + 1);

  /// A load ended with [loadedUser], null for a guest.
  CurrentUserState loaded(User? loadedUser) {
    final previous = user;
    final replaced =
        previous != null && loadedUser != null && previous.id != loadedUser.id;
    return copyWith(
      user: loadedUser == null ? null : _withRestriction(loadedUser),
      status: const StateStatus.success(),
      lastSettledWasGuest: loadedUser == null,
      accountChanges: replaced ? accountChanges + 1 : accountChanges,
      lastFailure: null,
    );
  }

  /// A load failed; the last known user stays.
  CurrentUserState failed(Failure failure) => copyWith(
    status: StateStatus.error(failure),
    lastSettledWasGuest: false,
    lastFailure: failure,
  );

  /// The user signed out: a known guest.
  CurrentUserState signedOut() => loaded(null).copyWith(restriction: null);

  /// The account answer carries the status only: a suspended or banned
  /// account gets the reported reason and end date, or just its status when
  /// none are known.
  User _withRestriction(User user) {
    if (user.status != UserStatus.suspended &&
        user.status != UserStatus.banned) {
      return user;
    }
    final reported = restriction;
    return user.withRestriction(
      reported != null && reported.status == user.status
          ? reported
          : AccountRestriction(status: user.status),
    );
  }

  /// Whether a load has ended: the state is neither initial nor loading.
  bool get isSettled => !status.isLoading && !status.isInitial;

  /// Whether nobody is signed in for sure: the last load found a guest, or the
  /// person signed out, and no load runs.
  bool get isKnownGuest => user == null && status.isSuccess;
}
