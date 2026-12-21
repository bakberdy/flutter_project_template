import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';
import 'package:shared/src/common/domain/repositories/account_restriction_repository.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';
import 'package:shared/src/features/current_user/domain/usecases/user_profile_use_case_tracking.dart';

/// How long one load of the current user may take.
const currentUserRequestTimeout = Duration(seconds: 10);

/// How long [RefreshCurrentUserUseCase.settled] waits for a load to end.
const settledUserTimeout = Duration(seconds: 5);

/// Loads the signed-in user into the [UserRepository].
///
/// A new load cancels the one still running, whose answer is then dropped,
/// so the repository always ends with the answer to the last request.
@lazySingleton
class RefreshCurrentUserUseCase {
  RefreshCurrentUserUseCase(this._users, this._restrictions);

  final UserRepository _users;
  final AccountRestrictionRepository _restrictions;

  Future<void>? _running;

  /// Loads the user; completes when this load has ended or was replaced.
  Future<void> call() {
    final cancelToken = ApiCancelToken();
    _users.startLoad(cancelToken);
    _users.hold(_users.state.loading());
    final running = _load(cancelToken);
    _running = running;
    return running.whenComplete(() {
      if (identical(_running, running)) _running = null;
    });
  }

  /// Loads the user again and returns the state that load ends with, or the
  /// state of a later load that replaced it; null once the repository is
  /// disposed.
  Future<CurrentUserState?> refreshed() async {
    await call();
    for (var running = _running; running != null; running = _running) {
      await running;
    }
    return _users.isClosed ? null : _users.state;
  }

  /// The user once no load is running: a signed-in user is not taken for a
  /// guest while the first load runs, and a verified phone is seen right
  /// after the flow closes. With [refresh] a new load is started first and its
  /// result awaited. After [timeout] the held user is used.
  Future<User?> settled({
    bool refresh = false,
    Duration timeout = settledUserTimeout,
  }) async {
    if (!refresh && _users.state.isSettled) return _users.state.user;
    final settled = _users.changes.firstWhere(
      (state) => state.isSettled,
      // The repository was disposed before a load ended.
      orElse: () => _users.state,
    );
    if (refresh) unawaited(call());
    final state = await settled.timeout(
      timeout,
      onTimeout: () => _users.state,
    );
    return state.user;
  }

  Future<void> _load(ApiCancelToken cancelToken) async {
    final result = await _fetch(cancelToken);
    if (!identical(_users.loadToken, cancelToken)) return;
    _users.endLoad();
    final state = _users.state;
    _users.hold(
      result.fold(
        state.failed,
        state.loaded,
      ),
    );
  }

  /// The user of the stored session, none when nobody is signed in. A
  /// request that takes longer than [currentUserRequestTimeout] fails.
  FutureEither<User?> _fetch(ApiCancelToken cancelToken) async {
    final session = await _users.hasSession();
    final failure = session.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    if (!session.getOrElse(() => false)) {
      // Nobody is signed in: the user saved on the device is stale.
      await _users.forgetSavedUser();
      return const Right(null);
    }
    return trackUserProfileUseCase(
      _users
          .getCurrentUser(cancelToken: cancelToken)
          .then((result) => result.map(_withRestriction)),
      'get_current_user',
    ).timeout(
      currentUserRequestTimeout,
      onTimeout: () => const Left(
        TimeoutFailure(
          source: 'RefreshCurrentUserUseCase.timeout',
          details: FailureDetails(statusCode: 0),
        ),
      ),
    );
  }

  /// The current-account response carries the status only: a suspended or
  /// banned account gets the held reason and end date, or just its status
  /// when none are known. The restriction repository is not touched here: a
  /// late answer must not wipe fresh details. It is cleared on sign-out,
  /// sign-in, session end and a pending deletion.
  User _withRestriction(User user) {
    if (user.status != UserStatus.suspended &&
        user.status != UserStatus.banned) {
      return user;
    }
    final held = _restrictions.current;
    return user.withRestriction(
      held != null && held.status == user.status
          ? held
          : AccountRestriction(status: user.status),
    );
  }
}
