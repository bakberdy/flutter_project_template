import 'dart:async';

import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:shared/shared.dart';

/// What the app does when the API layer reports the state of the account
///.
///
/// - A restriction (the `account_restriction` of a refresh, or a refused
///   operation of a restricted session) is kept in the
///   [AccountRestrictionHolder] and the user is refreshed, so the root
///   resolver switches to the restricted state. No token is cleared.
/// - A pending deletion (the session was ended by the refresh) removes the
///   sign-in and the registration from the root stack, forgets the held
///   restriction and reloads
///   the user. Once the user has settled as a guest, the deletion notice
///   opens by its path, once. It never opens while a user is signed in: the
///   route guard refuses it then.
class AccountStateCoordinator {
  AccountStateCoordinator({
    required this.watchUser,
    required this.refreshUser,
    required this.restrictionHolder,
    required this.openPath,
    required this.closeFlows,
  });

  /// The held user and its changes.
  final WatchCurrentUserUseCase watchUser;

  /// Loads the user again.
  final RefreshCurrentUserUseCase refreshUser;
  final AccountRestrictionHolder restrictionHolder;

  /// Removes the sign-in flow and the registration from the root stack.
  final VoidCallback closeFlows;

  /// Opens a path above the current screen.
  final void Function(String path) openPath;

  ApiClientFactory? _factory;
  Future<void> Function(AccountStateReport)? _handler;

  /// Reports of [factory] go to [handle].
  void bind(ApiClientFactory factory) {
    _factory = factory;
    Future<void> handler(AccountStateReport report) async => handle(report);
    _handler = handler;
    factory.registerAccountStateHandler(handler);
  }

  bool _disposed = false;

  void dispose() {
    _disposed = true;
    unawaited(_noticeWait?.cancel());
    _noticeWait = null;
    final handler = _handler;
    if (handler != null) _factory?.unregisterAccountStateHandler(handler);
  }

  void handle(AccountStateReport report) {
    if (_disposed) return;
    switch (report) {
      case AccountRestrictionReport():
        _onRestriction(report);
      case AccountDeletionPendingReport(:final dueOn):
        // The session ended: the user reloads as a guest, who then sees the
        // notice above Home.
        closeFlows();
        restrictionHolder.clear();
        _openNoticeOnceGuest(dueOn);
        _refresh();
    }
  }

  /// How long a pending notice waits for the user to settle. The user bloc
  /// ends every load within 10 seconds.
  static const _noticeTimeout = Duration(seconds: 15);

  StreamSubscription<CurrentUserState>? _noticeWait;

  /// Opens the notice when the user settles as a guest. A load that was
  /// already running may still end with the old user; the wait goes on past
  /// it. A newer report replaces a waiting one, so the notice opens once.
  void _openNoticeOnceGuest(DateTime? dueOn) {
    unawaited(_noticeWait?.cancel());
    _noticeWait = watchUser()
        .where((state) => state.status.isSuccess && state.user == null)
        .take(1)
        .timeout(_noticeTimeout, onTimeout: (sink) => sink.close())
        .listen((_) {
          _noticeWait = null;
          openPath(
            ClientProfilePaths.deletionNoticeDue(
              dueOn: dueOn?.toIso8601String(),
            ),
          );
        });
  }

  void _onRestriction(AccountRestrictionReport report) {
    final restriction = AccountRestriction(
      status: report.banned ? UserStatus.banned : UserStatus.suspended,
      reason: report.statusReason,
      blockedUntil: report.blockedUntil,
    );
    restrictionHolder.hold(restriction);

    final state = watchUser.current;
    final user = state.user;
    if (user?.restriction == restriction) return;
    // A refused operation always switches the state. A restricted refresh
    // does when a user is shown and no load is running (a running load
    // already reads the restricted status).
    if (report.blockedOperation || (user != null && !state.status.isLoading)) {
      _refresh();
    }
  }

  bool _refreshing = false;

  /// One refresh at a time: parallel reports share it.
  void _refresh() {
    if (_refreshing) return;
    _refreshing = true;
    unawaited(refreshUser());
    unawaited(
      watchUser()
          .firstWhere((state) => !state.status.isLoading)
          .timeout(const Duration(seconds: 15))
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(() => _refreshing = false),
    );
  }
}
