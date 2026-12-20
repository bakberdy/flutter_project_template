import 'dart:async';

import 'package:client_profile/src/features/current_user/domain/contracts/current_user_holder.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/get_current_user_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// How long one load of the current user may take.
const currentUserRequestTimeout = Duration(seconds: 10);

/// How long [RefreshCurrentUserUseCase.settled] waits for a load to end.
const settledUserTimeout = Duration(seconds: 5);

/// Loads the signed-in user into the [CurrentUserHolder].
///
/// A new load cancels the one still running, whose answer is then dropped,
/// so the holder always ends with the answer to the last request.
@lazySingleton
class RefreshCurrentUserUseCase {
  RefreshCurrentUserUseCase(this._getCurrentUser, this._holder);

  final GetCurrentUserUseCase _getCurrentUser;
  final CurrentUserHolder _holder;

  ApiCancelToken? _cancelToken;
  int _generation = 0;
  Future<void>? _running;

  /// Loads the user; completes when this load has ended or was replaced.
  Future<void> call() {
    _cancelToken?.cancel();
    final cancelToken = _cancelToken = ApiCancelToken();
    final generation = ++_generation;
    _holder.hold(_holder.state.copyWith(status: const StateStatus.loading()));
    final running = _load(cancelToken, generation);
    _running = running;
    return running.whenComplete(() {
      if (identical(_running, running)) _running = null;
    });
  }

  /// Stops the running load: its answer is dropped.
  void cancel() {
    _cancelToken?.cancel();
    _cancelToken = null;
    _generation++;
  }

  /// Loads the user again and returns the state that load ends with, or the
  /// state of a later load that replaced it; null once the holder is disposed.
  Future<CurrentUserState?> refreshed() async {
    await call();
    for (var running = _running; running != null; running = _running) {
      await running;
    }
    return _holder.isClosed ? null : _holder.state;
  }

  /// The user once no load is running: a signed-in user is not taken for a
  /// guest while the first load runs, and a verified phone is seen right
  /// after the flow closes. With [refresh] a new load is started first and its
  /// result awaited. After [timeout] the held user is used.
  Future<User?> settled({
    bool refresh = false,
    Duration timeout = settledUserTimeout,
  }) async {
    if (!refresh && _holder.state.isSettled) return _holder.state.user;
    final settled = _holder.changes.firstWhere(
      (state) => state.isSettled,
      // The holder was disposed before a load ended.
      orElse: () => _holder.state,
    );
    if (refresh) unawaited(call());
    final state = await settled.timeout(
      timeout,
      onTimeout: () => _holder.state,
    );
    return state.user;
  }

  Future<void> _load(ApiCancelToken cancelToken, int generation) async {
    final result = await _getCurrentUser((
      cancelToken: cancelToken,
      timeout: currentUserRequestTimeout,
    ));
    if (generation != _generation) return;
    _cancelToken = null;
    final state = _holder.state;
    _holder.hold(
      result.fold(
        (failure) => state.copyWith(status: StateStatus.error(failure)),
        (user) =>
            state.copyWith(user: user, status: const StateStatus.success()),
      ),
    );
  }
}
