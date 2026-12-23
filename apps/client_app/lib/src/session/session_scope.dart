import 'dart:async';

import 'package:client_app/src/router/client_app_route_guard.dart';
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
/// - It owns the [UserBloc], the [SessionBloc] and the [NavigationBloc] with
///   its listener: it provides them above the app, where every screen reads
///   them from the context.
/// - It owns the router. The guard reads the current states of [UserBloc] and
///   [SessionBloc] through closures, so the guard and the screens always see
///   the same user. It also owns what tells that a route is still entering.
/// - It reports to the [SessionBloc] what only it can see: the commands of
///   the navigation Bloc, the reports of the API layer, the changes of
///   the user and, while a re-sign-in runs, whether its flow is still on the
///   root stack. The `SessionListener` that `AppOverlays` builds runs what each
///   phase calls for.
/// - It tells the [NavigationBloc] when a link may open.
///
/// Everything it creates ends with it.
class SessionScope extends StatefulWidget {
  const SessionScope({required this.builder, this.savedUser, super.key});

  /// The user saved on the device: the first route is decided with it.
  final User? savedUser;

  /// Builds the app with the objects this scope owns.
  final Widget Function(
    BuildContext context,
    ClientAppRouter router,
    RouteEntryTransitions routeEntryTransitions,
  )
  builder;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  final NavigationBloc _navigation = sl<NavigationBloc>();
  final SessionBloc _session = sl<SessionBloc>();
  late final UserBloc _user = sl<UserBloc>(param1: widget.savedUser);

  late final ClientAppRouter _router = ClientAppRouter(
    routeGuard: ClientAppRouteGuard(
      isSignedIn: () => _user.state.user != null,
      accountStatus: () => _user.state.user?.status,
      sessionEnded: () => _session.state.phase.sessionEnded,
      saveIntent: (intent) async {
        await sl<SavePendingIntentUseCase>()(intent);
      },
    ),
  );

  /// Holds pointers while a route enters, for every navigator of the app.
  final RouteEntryTransitions _routeEntryTransitions = RouteEntryTransitions();

  StreamSubscription<ApiReport>? _reports;

  @override
  void initState() {
    super.initState();
    _reports = sl<ApiClient>(instanceName: 'protectedApiClient').reports.listen(
      _onReport,
    );
    _loadUser();
    // A link of a cold start opens once the user is known.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_markLinksReady()),
    );
  }

  /// What the API layer reports goes to the [SessionBloc], with what is shown
  /// at that moment.
  void _onReport(ApiReport report) {
    final state = _user.state;
    switch (report) {
      case SessionEndedReport(:final reason):
        _user.add(const UserEvent.restrictionEnded());
        final navigatorContext = _router.navigatorKey.currentContext;
        _session.add(
          SessionEvent.ended(
            reason: reason,
            userId: state.user?.id,
            canShow: navigatorContext != null && navigatorContext.mounted,
            guestKnown: state.isKnownGuest,
          ),
        );
      case AccountStateApiReport(:final report):
        _user.add(UserEvent.accountStateReported(report));
        _session.add(
          SessionEvent.accountStateReported(
            report: report,
            userShown: state.user != null,
            userLoading: state.status.isLoading,
            shownRestriction: state.user?.restriction,
          ),
        );
      case ServiceUnavailableReport():
        break;
    }
  }

  void _loadUser() => _user.add(const UserEvent.refreshRequested());

  /// Whether what the device kept for the user has to go: a guest is known, or
  /// the user was replaced.
  bool _userLeft(CurrentUserState previous, CurrentUserState current) =>
      current.isKnownGuest ||
      (previous.user != null && current.user?.id != previous.user?.id);

  void _onUserChanged(BuildContext context, CurrentUserState state) =>
      _session.add(
        SessionEvent.userChanged(
          userId: state.user?.id,
          load: switch (state.status) {
            final status when status.isError => SessionUserLoad.failed,
            final status when status.isSuccess => SessionUserLoad.loaded,
            _ => SessionUserLoad.pending,
          },
        ),
      );

  /// A re-sign-in is open: looks at the root stack after every frame, so a
  /// flow that the user leaves with Back, that a guard swaps, or that another
  /// part of the app removes, is noticed. A number with no account swaps one
  /// flow for the other, which keeps the re-sign-in open until the registration
  /// completes or closes.
  void _onReSignIn(BuildContext context, SessionState state) {
    WidgetsBinding.instance
      ..addPostFrameCallback(_lookAtFlow)
      // The push begins: the stack changes in the next frame.
      ..scheduleFrame();
  }

  /// Decides from the root stack, after the frame, whether the flow is closed:
  /// `/sign-in` is not on it, after it was or its push ended.
  void _lookAtFlow(Duration _) {
    if (!mounted) return;
    final phase = _session.state.phase;
    if (phase is! SessionReSigningIn) return;
    if (AuthFlowRoutes.isOpen(_router)) {
      if (!phase.flowSeen) _session.add(const SessionEvent.flowSeen());
    } else if (phase.flowSeen || phase.pushEnded) {
      return _session.add(const SessionEvent.flowClosed());
    }
    WidgetsBinding.instance.addPostFrameCallback(_lookAtFlow);
  }

  /// The user logs out: what they were about to do is forgotten first, so it
  /// cannot race with a later save, then the session is closed. It is not a
  /// session end: no prompt shows. Their pages close last: from then on the
  /// guard opens none of them, so one opened while the log-out ran closes too.
  Future<void> _signOut() async {
    try {
      _navigation.add(const NavigationEvent.tabTaken());
      await sl<ClearPendingIntentUseCase>()(const NoParams());
    } finally {
      await sl<LogOutUseCase>()((beforeSignOut: _removePushToken));
      if (!_user.isClosed) _user.add(const UserEvent.signedOut());
      if (mounted) AuthFlowRoutes.closePages(_router);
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
    if (!mounted) return;
    _router.removeWhere((route) => route.name == DeleteAccountRoute.name);
    _forgetKeptData();
    _user.add(const UserEvent.restrictionEnded());
    _session.add(SessionEvent.deletionRequested(dueOn: dueOn));
  }

  Future<void> _markLinksReady() async {
    try {
      if (!_user.state.isSettled) {
        await _user.stream
            .firstWhere((state) => state.isSettled, orElse: () => _user.state)
            .timeout(settledUserTimeout, onTimeout: () => _user.state);
      }
    } on Object catch (error, stackTrace) {
      sl<Talker>().error('User not settled for links', error, stackTrace);
    }
    if (mounted) _navigation.add(const NavigationEvent.linksReady());
  }

  @override
  void dispose() {
    unawaited(_reports?.cancel());
    _router.dispose();
    unawaited(_user.close());
    unawaited(_session.close());
    unawaited(_navigation.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _navigation),
      BlocProvider.value(value: _session),
      BlocProvider.value(value: _user),
    ],
    child: MultiBlocListener(
      listeners: [
        BlocListener<UserBloc, CurrentUserState>(
          listenWhen: _userLeft,
          listener: (_, _) => _forgetKeptData(),
        ),
        BlocListener<UserBloc, CurrentUserState>(listener: _onUserChanged),
        BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) =>
              previous.phase is! SessionReSigningIn &&
              current.phase is SessionReSigningIn,
          listener: _onReSignIn,
        ),
        // The push ended: the stack changes in the next frame.
        BlocListener<SessionBloc, SessionState>(
          listenWhen: (_, current) => current.phase is SessionReSigningIn,
          listener: (_, _) => WidgetsBinding.instance.scheduleFrame(),
        ),
      ],
      child: NavigationListener(
        router: _router,
        onAuthenticated: () {
          _user.add(const UserEvent.restrictionEnded());
          _session.add(const SessionEvent.signedIn());
        },
        onLoggedOut: () => unawaited(_signOut()),
        onRefreshUser: _loadUser,
        onAccountDeletionRequested: _onAccountDeletionRequested,
        onNavigationError: (error, stackTrace) => sl<Talker>().error(
          'Navigation command failed',
          error,
          stackTrace,
        ),
        child: Builder(
          builder: (context) =>
              widget.builder(context, _router, _routeEntryTransitions),
        ),
      ),
    ),
  );
}
