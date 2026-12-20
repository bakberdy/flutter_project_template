import 'dart:async';

import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:shared/shared.dart';

/// What the app does once the user signed in or registered: the one sequence
/// after `NavigationController.authenticated()`.
///
/// - After an expired session the `SessionEndCoordinator` ends the re-sign-in
///   ([completeReSignIn]); nothing resumes.
/// - Otherwise the user is reloaded and the wait ends when the load settles.
///   With a loaded user the flow is removed, a registration selects Home,
///   the sequence waits for the route to leave the navigator (a prompt opened
///   earlier would leave with it) and the pending intent resumes. When the
///   load fails the flow is removed and the pages above the shell close, so
///   the failure page with Retry shows; the intent stays stored.
/// - A second `authenticated` while the sequence runs is ignored.
/// - After [dispose] a sequence that is still waiting stops at its next step:
///   it never touches the router or the user again.
class SessionStartCoordinator {
  SessionStartCoordinator({
    required this.refreshUser,
    required this.completeReSignIn,
    required this.closeFlows,
    required this.closePages,
    required this.flowLeft,
    required this.tabSelection,
    required this.resumeIntent,
    this.onError,
  });

  /// Loads the signed-in user.
  final RefreshCurrentUserUseCase refreshUser;

  /// Ends a re-sign-in after an expired session; true when it was one.
  final bool Function() completeReSignIn;

  /// Removes the sign-in flow and the registration from the root stack;
  /// true when the registration was open.
  final bool Function() closeFlows;

  /// Closes the pages above the shell.
  final VoidCallback closePages;

  /// Completes once a route that was just removed has left the navigator.
  final Future<void> Function() flowLeft;

  /// The shell selects the tab asked for here.
  final PendingTabSelection tabSelection;

  /// Resumes what the guest was about to do, for the loaded user.
  final Future<void> Function(User user) resumeIntent;

  /// Told about errors that are swallowed.
  final void Function(Object error, StackTrace stackTrace)? onError;

  bool _running = false;
  bool _disposed = false;

  /// The app is going away: a running sequence ends without acting.
  void dispose() => _disposed = true;

  /// The user signed in or registered.
  Future<void> onAuthenticated() async {
    if (_running) return;
    _running = true;
    try {
      if (_disposed || completeReSignIn()) return;
      await _start();
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);
    } finally {
      _running = false;
    }
  }

  Future<void> _start() async {
    final CurrentUserState? settled;
    try {
      settled = await refreshUser.refreshed();
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);
      if (!_disposed) _loadFailed();
      return;
    }
    // The holder is disposed: the app is going away.
    if (settled == null || _disposed) return;

    final user = settled.user;
    if (user == null) {
      _loadFailed();
      return;
    }

    final registered = closeFlows();
    // A pending tab requested later wins over Home.
    if (registered) tabSelection.request(ClientMainTab.home);
    await flowLeft();
    if (_disposed) return;
    await resumeIntent(user);
  }

  /// The failure page with Retry shows over the guest; the intent stays for
  /// the next sign-in.
  void _loadFailed() {
    closeFlows();
    closePages();
  }
}
