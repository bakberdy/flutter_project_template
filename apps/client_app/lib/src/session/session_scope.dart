import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The session of the app: creates, starts and disposes what reacts to the
/// user signing in, out or losing the session, and provides what screens read
/// from the context.
///
/// - It owns the [NavigationBloc] and its listener, the [SessionBloc]
///   (provided above the app, closed with this scope), the handlers it has on
///   [ApiClientFactory], and the call that tells [IncomingLinks] the user is
///   settled.
/// - It reports to the [SessionBloc] what only it can see: the commands of
///   the navigation Bloc, the reports of the API layer, the changes of
///   the user and, while a re-sign-in runs, whether its flow is still on the
///   root stack. The `SessionListener` that `AppOverlays` builds runs what each
///   phase calls for.
/// - It creates the one [UserBloc] of the app and provides it above the app;
///   every screen reads it from the context.
/// - It reads the objects that outlive it from the container
///   (`registerAppObjects`): the router. It
///   never closes those; the container does, after this scope is gone.
class SessionScope extends StatefulWidget {
  const SessionScope({required this.child, super.key});

  final Widget child;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  final ClientAppRouter _router = sl<ClientAppRouter>();
  final RefreshCurrentUserUseCase _refreshUser =
      sl<RefreshCurrentUserUseCase>();
  final WatchCurrentUserUseCase _watchUser = sl<WatchCurrentUserUseCase>();
  final NavigationBloc _navigation = sl<NavigationBloc>();
  final SessionBloc _session = sl<SessionBloc>();

  StreamSubscription<Object?>? _userSubscription;
  Future<void> Function(SessionEndReason)? _endHandler;
  Future<void> Function(AccountStateReport)? _accountStateHandler;

  /// The user shown last, null for a guest.
  String? _userId;

  /// A flow was on the root stack since the re-sign-in began.
  bool _flowSeen = false;
  bool _watchingFlow = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _userId = _watchUser.current.user?.id;
    _session.add(const SessionEvent.started());
    _userSubscription = _watchUser
        .connect(const NoParams())
        .listen((change) => change.fold((_) {}, _onUserChanged));
    _bindApiClientFactory();
    unawaited(_refreshUser(CurrentUserRefresh.load));
    // A link of a cold start opens once the user is known.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_markLinksReady()),
    );
  }

  /// Reports of the factory go to the [SessionBloc]. They are not awaited: the
  /// interceptor waits for its handler, and the dialog waits for the user.
  void _bindApiClientFactory() {
    Future<void> onSessionEnded(SessionEndReason reason) async {
      if (_disposed) return;
      final navigatorContext = _router.navigatorKey.currentContext;
      _session.add(
        SessionEvent.ended(
          reason: reason,
          userId: _watchUser.current.user?.id,
          canShow: navigatorContext != null && navigatorContext.mounted,
        ),
      );
    }

    Future<void> onAccountState(AccountStateReport report) async {
      if (_disposed) return;
      final state = _watchUser.current;
      _session.add(
        SessionEvent.accountStateReported(
          report: report,
          userShown: state.user != null,
          userLoading: state.status.isLoading,
          shownRestriction: state.user?.restriction,
        ),
      );
    }

    _endHandler = onSessionEnded;
    _accountStateHandler = onAccountState;
    _apiClientFactory
      ..registerSessionEndHandler(onSessionEnded)
      ..registerAccountStateHandler(onAccountState);
  }

  void _onUserChanged(CurrentUserState state) {
    if (_disposed) return;
    final userId = state.user?.id;
    final knownGuest = userId == null && state.status.isSuccess;
    final replaced = _userId != null && userId != _userId;
    _userId = userId;
    if (knownGuest || replaced) _forgetKeptData();
    _session.add(
      SessionEvent.userChanged(
        userId: userId,
        load: switch (state.status) {
          final status when status.isError => SessionUserLoad.failed,
          final status when status.isSuccess => SessionUserLoad.loaded,
          _ => SessionUserLoad.pending,
        },
      ),
    );
  }

  /// A re-sign-in is open: looks at the root stack after every frame, so a
  /// flow that the user leaves with Back, that a guard swaps, or that another
  /// part of the app removes, is noticed. A number with no account swaps one
  /// flow for the other, which keeps the re-sign-in open until the registration
  /// completes or closes.
  void _onPhase(BuildContext context, SessionState state) {
    if (state.phase is! SessionReSigningIn) return;
    if (!_watchingFlow) {
      _watchingFlow = true;
      _flowSeen = false;
      WidgetsBinding.instance.addPostFrameCallback(_lookAtFlow);
    }
    // The push began or ended: the stack changes in the next frame.
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Decides from the root stack, after the frame, whether the flow is closed:
  /// `/sign-in` is not on it, after it was or its push ended.
  void _lookAtFlow(Duration _) {
    final phase = _session.state.phase;
    if (_disposed || phase is! SessionReSigningIn) {
      _watchingFlow = false;
      return;
    }
    if (AuthFlowRoutes.isOpen(_router)) {
      _flowSeen = true;
    } else if (_flowSeen || phase.pushEnded) {
      _watchingFlow = false;
      _session.add(const SessionEvent.flowClosed());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback(_lookAtFlow);
  }

  /// The user logs out: what they were about to do is forgotten first, so it
  /// cannot race with a later save, then the session is closed. It is not a
  /// session end: no prompt shows.
  Future<void> _signOut() async {
    try {
      _navigation.add(const NavigationEvent.tabTaken());
      await sl<ClearPendingIntentUseCase>()(const NoParams());
    } finally {
      unawaited(sl<LogOutUseCase>()((beforeSignOut: _removePushToken)));
    }
  }

  /// The device's push token goes while the session is still valid; without
  /// push in the container there is nothing to remove.
  Future<void> _removePushToken() async {
    if (!sl.isRegistered<UnregisterPushTokenUseCase>()) return;
    await sl<UnregisterPushTokenUseCase>()(const NoParams());
  }

  /// What the device keeps for the user belongs to the one who left: it goes
  /// after a log-out, an ended session and an account deletion. The profile
  /// photos go first, before the next frame shows somebody else. None of the
  /// three waits for another.
  void _forgetKeptData() {
    unawaited(sl<ForgetProfilePhotosUseCase>()(const NoParams()));
    unawaited(_forgetNotifications());
    unawaited(sl<ForgetDataExportUseCase>()(const NoParams()));
  }

  Future<void> _forgetNotifications() async {
    if (!sl.isRegistered<ForgetNotificationsUseCase>()) return;
    await sl<ForgetNotificationsUseCase>()(const NoParams());
  }

  /// The deletion flow closes and the session handles the request. The kept
  /// data goes at once: the reload that finds the guest may fail.
  void _onAccountDeletionRequested(DateTime dueOn) {
    if (_disposed) return;
    _router.removeWhere((route) => route.name == DeleteAccountRoute.name);
    _forgetKeptData();
    _session.add(SessionEvent.deletionRequested(dueOn: dueOn));
  }

  Future<void> _markLinksReady() async {
    try {
      await _refreshUser(CurrentUserRefresh.settle);
    } on Object catch (error, stackTrace) {
      sl<Talker>().error('User not settled for links', error, stackTrace);
    }
    if (!_disposed) sl<IncomingLinks>().markReady();
  }

  @override
  void dispose() {
    _disposed = true;
    final endHandler = _endHandler;
    if (endHandler != null) {
      _apiClientFactory.unregisterSessionEndHandler(endHandler);
    }
    final accountStateHandler = _accountStateHandler;
    if (accountStateHandler != null) {
      _apiClientFactory.unregisterAccountStateHandler(accountStateHandler);
    }
    unawaited(_userSubscription?.cancel());
    unawaited(_session.close());
    unawaited(_navigation.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _navigation),
      BlocProvider.value(value: _session),
      BlocProvider(
        create: (context) =>
            context.di<UserBloc>()..add(const UserEvent.started()),
      ),
    ],
    child: BlocListener<SessionBloc, SessionState>(
      listenWhen: (previous, current) => previous.phase != current.phase,
      listener: _onPhase,
      child: NavigationListener(
        router: _router,
        onAuthenticated: () => _session.add(const SessionEvent.signedIn()),
        onLoggedOut: () => unawaited(_signOut()),
        onRefreshUser: () => unawaited(_refreshUser(CurrentUserRefresh.load)),
        onAccountDeletionRequested: _onAccountDeletionRequested,
        onNavigationError: (error, stackTrace) => sl<Talker>().error(
          'Navigation command failed',
          error,
          stackTrace,
        ),
        child: widget.child,
      ),
    ),
  );
}
