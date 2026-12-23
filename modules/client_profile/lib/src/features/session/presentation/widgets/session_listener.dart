import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/presentation/blocs/session/session_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Runs what the phase of the session calls for and reports the answers to the
/// [SessionBloc] above it, which it never owns. It is not a user logout: no
/// logout event is dispatched.
///
/// - [SessionExpiredPrompt]: a "Sign in" dialog over the current screen. "Sign
///   in" opens `/sign-in` by path over it; "Not now" ends in guest mode.
/// - [SessionRevokedNotice]: a "You were signed out" popup, then guest mode.
/// - Guest mode ([SessionEndedSettling]): the user loads again and the pages
///   above the shell close.
/// - [SessionStarting] and [SessionClosing]: the user loads; then the flow
///   closes and the pending intent resumes (or
///   the pages above the shell close when the load failed, so the failure page
///   with Retry shows). After a re-sign-in the flow closes onto the same
///   screen; another account also closes the pages and forgets the previous
///   intent.
/// - [SessionDeletionNoticePending]: the flows close and the user loads; once
///   the guest is known the deletion notice opens by path, once. A guest that
///   does not settle in time gets no notice.
///
/// The widget sits below the root navigator ([navigatorKey]), which shows the
/// dialogs. What only the app can do (the router, the shell, the intent
/// prompt) comes in through callbacks. The user reloads through [UserBloc].
class SessionListener extends StatefulWidget {
  const SessionListener({
    required this.navigatorKey,
    required this.openPath,
    required this.closeFlows,
    required this.flowLeft,
    required this.closePages,
    required this.resumeIntent,
    required this.selectTab,
    required this.child,
    super.key,
    this.onError,
  });

  /// The root navigator: its context shows the dialogs.
  final GlobalKey<NavigatorState> navigatorKey;

  /// Pushes `path` on the root stack; completes when the page is closed.
  final Future<void> Function(String path) openPath;

  /// Removes the sign-in flow from the root stack.
  final VoidCallback closeFlows;

  /// Completes once a route that was just removed has left the navigator.
  final Future<void> Function() flowLeft;

  /// Closes the pages above the shell.
  final VoidCallback closePages;

  /// Resumes what the guest was about to do, for the loaded user.
  final Future<void> Function(User user) resumeIntent;

  /// Asks the shell to select a tab, or drops a request that is still waiting
  /// when `tab` is null.
  final void Function(ClientMainTab? tab) selectTab;

  /// Told about errors that are swallowed.
  final void Function(Object error, StackTrace stackTrace)? onError;

  final Widget child;

  @override
  State<SessionListener> createState() => _SessionListenerState();
}

class _SessionListenerState extends State<SessionListener> {
  /// How long a pending deletion notice waits for the guest to settle. Every
  /// load of the user ends within 10 seconds.
  static const _noticeTimeout = Duration(seconds: 15);

  late final SessionBloc _bloc = context.read<SessionBloc>();
  late final UserBloc _user = context.read<UserBloc>();
  Timer? _noticeTimer;

  @override
  void dispose() {
    _noticeTimer?.cancel();
    super.dispose();
  }

  void _loadUser() => _user.add(const UserEvent.refreshRequested());

  void _onPhase(BuildContext context, SessionState state) {
    _noticeTimer?.cancel();
    _enter(state.phase);
  }

  void _enter(SessionPhase phase) {
    switch (phase) {
      case SessionActive():
        break;
      case SessionStarting(load: SessionUserLoad.pending) ||
          SessionClosing(accountChange: null):
        unawaited(_reload());
      case SessionStarting(load: SessionUserLoad.loaded):
        unawaited(_resume());
      case SessionStarting():
        widget.closeFlows();
        widget.closePages();
        _bloc.add(const SessionEvent.flowClosed());
      case SessionExpiredPrompt():
        unawaited(_askToSignIn());
      case SessionRevokedNotice():
        unawaited(_tellRevoked());
      case SessionReSigningIn(flowSeen: false, pushEnded: false):
        unawaited(_openSignIn());
      case SessionReSigningIn():
        break;
      case SessionClosing(:final accountChange?):
        _finishReSignIn(accountChange);
      case SessionEndedSettling():
        _loadUser();
        widget.closePages();
      case SessionDeletionNoticePending(userSettled: false):
        widget.closeFlows();
        _loadUser();
        _noticeTimer = Timer(
          _noticeTimeout,
          () => _bloc.add(const SessionEvent.noticeAcknowledged()),
        );
      case SessionDeletionNoticePending(:final dueOn):
        _openDeletionNotice(dueOn);
    }
  }

  /// Loads the user and reports the answer: of this load, or of the last one
  /// that replaced it.
  Future<void> _reload() async {
    final loads = _user.state.loads;
    _loadUser();
    final state = await _user.stream.firstWhere(
      (state) => state.isSettled && state.loads > loads,
      // The app is going away.
      orElse: () => _user.state,
    );
    if (!mounted) return;
    _bloc.add(
      SessionEvent.userReloaded(
        userId: state.user?.id,
        load: state.status.isError
            ? SessionUserLoad.failed
            : SessionUserLoad.loaded,
      ),
    );
  }

  /// The user is loaded: the flow closes, and the pending intent resumes once
  /// the route has left the navigator.
  Future<void> _resume() async {
    try {
      widget.closeFlows();
      await widget.flowLeft();
      final user = mounted ? _user.state.user : null;
      if (user != null) await widget.resumeIntent(user);
    } on Object catch (error, stackTrace) {
      widget.onError?.call(error, stackTrace);
    } finally {
      if (mounted) _bloc.add(const SessionEvent.flowClosed());
    }
  }

  /// The flow closes onto the screen that fits [change].
  void _finishReSignIn(SessionAccountChange change) {
    widget.closeFlows();
    // Another account, or a guest, must not land on the previous user's
    // screens and forms: the root stack rebuilds itself when the user changes,
    // and the pages above it close.
    if (change != SessionAccountChange.same) widget.closePages();
    if (change == SessionAccountChange.another) unawaited(_forgetIntent());
    _bloc.add(const SessionEvent.flowClosed());
  }

  /// Forgets what the previous account was about to do.
  Future<void> _forgetIntent() async {
    widget.selectTab(null);
    try {
      await context.di<ClearPendingIntentUseCase>()(const NoParams());
    } on Object catch (error, stackTrace) {
      widget.onError?.call(error, stackTrace);
    }
  }

  Future<void> _askToSignIn() async {
    var signIn = false;
    final overlayContext = widget.navigatorKey.currentContext;
    if (overlayContext != null && overlayContext.mounted) {
      try {
        signIn =
            await DsAlert.show<bool>(
              overlayContext,
              title: overlayContext.l10n.sessionExpiredTitle,
              description: overlayContext.l10n.sessionExpiredDescription,
              primaryAction: DsOverlayAction<bool>(
                label: overlayContext.l10n.sessionExpiredSignIn,
                value: true,
              ),
              secondaryAction: DsOverlayAction<bool>(
                label: overlayContext.l10n.sessionExpiredNotNow,
                value: false,
              ),
            ) ??
            false;
      } on Object {
        // The dialog could not be shown: the person is signed out anyway.
      }
    }
    if (mounted) _bloc.add(SessionEvent.promptAnswered(signIn: signIn));
  }

  Future<void> _tellRevoked() async {
    final overlayContext = widget.navigatorKey.currentContext;
    if (overlayContext != null && overlayContext.mounted) {
      try {
        await DsAlert.show<void>(
          overlayContext,
          title: overlayContext.l10n.sessionRevokedTitle,
          description: overlayContext.l10n.sessionRevokedDescription,
          dismissible: false,
          primaryAction: DsOverlayAction<void>(
            label: overlayContext.l10n.sessionRevokedOk,
          ),
        );
      } on Object {
        // The popup could not be shown: the person is signed out anyway.
      }
    }
    if (mounted) _bloc.add(const SessionEvent.noticeAcknowledged());
  }

  /// Opens `/sign-in` by path. The push ends on Back, and when a refused push
  /// never shows the flow; it does not end when the flow is removed while
  /// covered.
  Future<void> _openSignIn() async {
    try {
      await widget.openPath(ClientAuthPaths.signIn);
    } on Object {
      // A refused push ends like Back.
    }
    if (mounted) _bloc.add(const SessionEvent.signInPushEnded());
  }

  void _openDeletionNotice(DateTime? dueOn) {
    unawaited(
      widget
          .openPath(
            ClientProfilePaths.deletionNoticeDue(
              dueOn: dueOn?.toIso8601String(),
            ),
          )
          .then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) =>
                widget.onError?.call(error, stackTrace),
          ),
    );
    _bloc.add(const SessionEvent.noticeAcknowledged());
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<SessionBloc, SessionState>(
        listenWhen: (previous, current) =>
            previous.userReloads != current.userReloads,
        listener: (_, _) => _loadUser(),
      ),
      BlocListener<SessionBloc, SessionState>(
        listenWhen: (previous, current) => previous.phase != current.phase,
        listener: _onPhase,
      ),
    ],
    child: widget.child,
  );
}
