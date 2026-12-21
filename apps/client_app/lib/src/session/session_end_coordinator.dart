import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/app/localization/client_app_localization_x.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What the app does when the session ends. It is not a user logout: no logout
/// event is dispatched.
///
/// - [SessionEndReason.expired]: a "Sign in" dialog over the current
///   screen. The stale user stays held while it is open, so
///   the screen and its form stay mounted. "Sign in" opens `/sign-in` over
///   it; signing in closes the flow onto the same screen. "Not now" or a
///   flow closed without signing in end in guest mode. The flow counts as
///   closed when, after a frame, neither `/sign-in` nor `/sign-up` is on the
///   root stack; a number with no account swaps one for the other, which
///   keeps the flow open and the stale user in place until the registration
///   completes or closes.
/// - [SessionEndReason.revoked]: a "You were signed out" popup, then guest
///   mode.
///
/// Only one dialog or popup is open at a time, and a guest sees none. After
/// the first report no further one is shown while the stale user is still
/// there; it is forgotten once the held user becomes a guest or another user.
class SessionEndCoordinator {
  SessionEndCoordinator({
    required this.watchUser,
    required this.refreshUser,
    required this.logOut,
    required this.router,
    required this.context,
    this.restrictionHolder,
    this.forgetIntent,
    this.closePages,
  }) {
    _userSubscription = watchUser().listen(_onUserState);
  }

  /// The held user and its changes.
  final WatchCurrentUserUseCase watchUser;

  /// Loads the user again.
  final RefreshCurrentUserUseCase refreshUser;

  /// Signs out on this device.
  final LogOutUseCase logOut;

  /// The root router: it opens `/sign-in` and tells whether a flow is open.
  final StackRouter router;

  /// Forgotten when the session ends, so a later sign-in starts clean.
  final AccountRestrictionHolder? restrictionHolder;

  /// Forgets what the previous account was about to do: when
  /// another account than the one that expired signs in again, and at a
  /// logout.
  final Future<void> Function()? forgetIntent;

  /// Closes the pages above the shell (a form of the signed-out user), so the
  /// person lands on the shell: when the session ended for good and the user
  /// is a guest again (the guest mode), and when another
  /// account signed in signed in.
  final VoidCallback? closePages;

  /// The context of the root navigator, or null before it exists.
  final BuildContext? Function() context;

  StreamSubscription<CurrentUserState>? _userSubscription;
  ApiClientFactory? _factory;
  Future<void> Function(SessionEndReason)? _factoryHandler;

  bool _busy = false;
  bool _ended = false;
  bool _reSigningIn = false;
  bool _closing = false;
  String? _staleUserId;

  /// A flow was on the root stack since the re-sign-in began.
  bool _flowSeen = false;

  /// The push of the flow ended without the flow on the stack.
  bool _pushEnded = false;
  bool _watching = false;
  bool _disposed = false;

  /// Whether the session has ended and the stale user is still shown: the
  /// person may sign in again, whatever the account status is.
  bool get sessionEnded => _ended;

  /// Reports of the factory's session endings go to [handle]. They are not
  /// awaited: the interceptor waits for its handler, and the dialog waits
  /// for the user.
  void bind(ApiClientFactory factory) {
    _factory = factory;
    Future<void> handler(SessionEndReason reason) async =>
        unawaited(handle(reason));
    _factoryHandler = handler;
    factory.registerSessionEndHandler(handler);
  }

  void dispose() {
    if (_disposed) return;
    final handler = _factoryHandler;
    if (handler != null) _factory?.unregisterSessionEndHandler(handler);
    _factoryHandler = null;
    _disposed = true;
    unawaited(_userSubscription?.cancel());
  }

  /// The user logs out: what they were about to do is forgotten first, so it
  /// cannot race with a later save, then the session is closed.
  Future<void> signOut() async {
    try {
      await forgetIntent?.call();
    } finally {
      unawaited(logOut(const NoParams()));
    }
  }

  /// Reports that the session ended. Always resolves; the dialog result is
  /// handled here.
  Future<void> handle(SessionEndReason reason) async {
    if (_disposed) return;
    restrictionHolder?.clear();
    if (_busy || _ended) return;
    final overlayContext = context();
    final user = watchUser.current.user;
    if (user == null || overlayContext == null || !overlayContext.mounted) {
      // A guest or a session that is still loading has no screen to keep:
      // the user is reloaded as a guest.
      unawaited(refreshUser());
      return;
    }

    _busy = true;
    _ended = true;
    _staleUserId = user.id;
    switch (reason) {
      case SessionEndReason.revoked:
        await _showRevoked(overlayContext);
      case SessionEndReason.expired:
        await _showExpired(overlayContext);
    }
  }

  /// Called once the user signed in again. Returns whether it ended a
  /// re-sign-in: then the flow closes after the user is refreshed, onto the
  /// same screen (or Home for another account). Otherwise the caller
  /// refreshes the user itself. A second call while closing does nothing.
  bool completeReSignIn() {
    if (!_reSigningIn) return false;
    if (_closing) return true;
    _closing = true;
    unawaited(_closeSignInAfterRefresh());
    return true;
  }

  Future<void> _showRevoked(BuildContext context) async {
    try {
      await DsAlert.show<void>(
        context,
        title: context.l10n.sessionRevokedTitle,
        description: context.l10n.sessionRevokedDescription,
        dismissible: false,
        primaryAction: DsOverlayAction<void>(
          label: context.l10n.sessionRevokedOk,
        ),
      );
    } on Object {
      // The popup could not be shown: the user is signed out anyway.
    } finally {
      _busy = false;
      _enterGuestMode();
    }
  }

  Future<void> _showExpired(BuildContext context) async {
    bool? signIn;
    try {
      signIn = await DsAlert.show<bool>(
        context,
        title: context.l10n.sessionExpiredTitle,
        description: context.l10n.sessionExpiredDescription,
        primaryAction: DsOverlayAction<bool>(
          label: context.l10n.sessionExpiredSignIn,
          value: true,
        ),
        secondaryAction: DsOverlayAction<bool>(
          label: context.l10n.sessionExpiredNotNow,
          value: false,
        ),
      );
    } on Object {
      signIn = false;
    }

    if (signIn ?? false) {
      // The flow keeps `_busy` set until it ends.
      _startReSignIn();
      return;
    }
    _busy = false;
    _enterGuestMode();
  }

  /// Opens `/sign-in` and watches the root stack for the flow to close.
  void _startReSignIn() {
    if (_disposed) return;
    _reSigningIn = true;
    _flowSeen = false;
    _pushEnded = false;
    _watchAfterFrames();
    unawaited(
      router
          .pushPath<Object?>(ClientAuthPaths.signIn)
          .then<void>(
            (_) => _onPushEnded(),
            onError: (Object _) => _onPushEnded(),
          ),
    );
  }

  /// The future of the push ends on Back, and when a refused push never shows
  /// the flow. It does not end when the flow is removed while covered or
  /// swapped for the registration, so it only asks for a look at the stack.
  void _onPushEnded() {
    _pushEnded = true;
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Looks at the root stack after every frame while the flow is open. A flow
  /// that the user leaves with Back, that a guard swaps, or that another part
  /// of the app removes, changes what the navigator shows, so a frame follows.
  void _watchAfterFrames() {
    if (_watching) return;
    _watching = true;
    void look(Duration _) {
      _checkFlow();
      if (_reSigningIn && !_closing && !_disposed) {
        WidgetsBinding.instance.addPostFrameCallback(look);
      } else {
        _watching = false;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback(look);
  }

  /// Decides from the root stack, after the frame, whether the flow is
  /// closed: neither `/sign-in` nor `/sign-up` is on it.
  void _checkFlow() {
    if (!_reSigningIn || _closing || _disposed) return;
    if (AuthFlowRoutes.isOpen(router)) {
      _flowSeen = true;
      return;
    }
    if (!_flowSeen && !_pushEnded) return;
    _reSigningIn = false;
    _busy = false;
    _enterGuestMode();
  }

  Future<void> _closeSignInAfterRefresh() async {
    CurrentUserState? fresh;
    try {
      fresh = await refreshUser.refreshed();
    } on Object {
      if (!_disposed) unawaited(refreshUser());
    } finally {
      _reSigningIn = false;
      _closing = false;
      _busy = false;
      _ended = false;
      // The app may have gone away while the user loaded: its router is
      // disposed then.
      if (!_disposed) _closeReSignIn(fresh);
    }
  }

  /// Closes the flow onto the screen that fits [fresh], the loaded state.
  void _closeReSignIn(CurrentUserState? fresh) {
    AuthFlowRoutes.close(router);
    if (fresh == null) return;
    final user = fresh.user;
    if (user?.id == _staleUserId) return;
    // Another account, or a guest, must not land on the previous user's
    // screens and forms: the root stack rebuilds itself when the user
    // changes, and the pages above it close.
    closePages?.call();
    if (user != null) unawaited(forgetIntent?.call());
  }

  void _enterGuestMode() {
    // The app went away while a dialog was open: nothing is left to show.
    if (_disposed) return;
    unawaited(refreshUser());
    closePages?.call();
  }

  void _onUserState(CurrentUserState state) {
    if (!_ended || _busy) return;
    final user = state.user;
    if (user == null || user.id != _staleUserId) _ended = false;
  }
}
