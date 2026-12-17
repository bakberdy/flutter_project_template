import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/account_state_coordinator.dart';
import 'package:client_app/src/session/app_account_deletion_handler.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_app/src/session/session_end_coordinator.dart';
import 'package:client_app/src/session/session_start_coordinator.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The session of the app (BRQ-01 S2, S8, A18, A19): creates, starts and
/// disposes what reacts to the user signing in, out or losing the session,
/// and provides what screens read from the context.
///
/// - It owns the [CoreNavigationBloc] and its listener, the start, end and
///   account-state coordinators, the handlers they have on
///   [ApiClientFactory], the account deletion handler, and the call that
///   tells [IncomingLinks] the user is settled.
/// - It reads the objects that outlive it from the container
///   (`registerSessionObjects`): the router, the `UserBloc`, the gates, the
///   registries. It never closes those; the container does, after this scope
///   is gone.
/// - It disposes the coordinators first, then the navigation bloc. A future
///   that was waiting then ends without touching the router or a bloc.
class SessionScope extends StatefulWidget {
  const SessionScope({required this.child, super.key});

  final Widget child;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  final ClientAppRouter _router = sl<ClientAppRouter>();
  final UserBloc _userBloc = sl<UserBloc>();
  final PendingTabSelection _tabSelection = sl<PendingTabSelection>();
  final PendingActionRegistry _pendingActions = sl<PendingActionRegistry>();
  final PendingIntentWriter _pendingWriter = sl<PendingIntentWriter>();
  final CoreNavigationBloc _navigation = CoreNavigationBloc();
  late final SessionEndCoordinator _sessionEnd = sl<SessionEndCoordinator>();
  late final SessionStartCoordinator _sessionStart = SessionStartCoordinator(
    userBloc: _userBloc,
    completeReSignIn: _sessionEnd.completeReSignIn,
    closeFlows: () => AuthFlowRoutes.close(_router),
    closePages: _router.popUntilRoot,
    flowLeft: AuthFlowRoutes.untilLeft,
    tabSelection: _tabSelection,
    resumeIntent: sl<PendingIntentCoordinator>().resume,
    onError: (error, stackTrace) =>
        sl<Talker>().error('Session start failed', error, stackTrace),
  );
  late final AccountStateCoordinator _accountState = AccountStateCoordinator(
    userBloc: _userBloc,
    restrictionHolder: sl<AccountRestrictionHolder>(),
    openPath: (path) => unawaited(_router.pushPath(path)),
    closeFlows: () => AuthFlowRoutes.close(_router),
  );

  /// A requested deletion ends the session on the server, so the tokens go,
  /// the flow closes and the deletion-pending state shows (BRQ-01 A19).
  late final AccountDeletionHandler _accountDeletion =
      AppAccountDeletionHandler(
        clearTokens: () async {
          try {
            await sl<TokenStorage>().clearTokens();
          } on Object catch (error, stackTrace) {
            sl<Talker>().error('Tokens not cleared', error, stackTrace);
          }
        },
        closeFlow: () {
          if (_disposed) return;
          _router.removeWhere((route) => route.name == DeleteAccountRoute.name);
        },
        report: (dueOn) =>
            _accountState.handle(AccountDeletionPendingReport(dueOn: dueOn)),
      );
  late final CurrentUserReader _currentUser = UserBlocCurrentUserReader(
    _userBloc,
  );
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _sessionEnd.bind(_apiClientFactory);
    _accountState.bind(_apiClientFactory);
    _userBloc.add(const UserEvent.refreshUser());
    // A link of a cold start opens once the user is known (Story 103.8).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_markLinksReady()),
    );
  }

  Future<void> _markLinksReady() async {
    try {
      await settledUser(_userBloc);
    } on Object catch (error, stackTrace) {
      sl<Talker>().error('User not settled for links', error, stackTrace);
    }
    if (!_disposed) sl<IncomingLinks>().markReady();
  }

  @override
  void dispose() {
    _disposed = true;
    _accountState.dispose();
    _sessionStart.dispose();
    _sessionEnd.dispose();
    unawaited(_navigation.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<CurrentUserReader>.value(value: _currentUser),
      RepositoryProvider<PendingIntentWriter>.value(value: _pendingWriter),
      RepositoryProvider<AccountDeletionHandler>.value(
        value: _accountDeletion,
      ),
      RepositoryProvider.value(value: _tabSelection),
      RepositoryProvider.value(value: _pendingActions),
      RepositoryProvider<PhoneVerificationGate>.value(
        value: sl<PhoneVerificationGate>(),
      ),
      RepositoryProvider<BeforeFirstJoinGate>.value(
        value: sl<BeforeFirstJoinGate>(),
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _navigation),
        BlocProvider.value(value: _userBloc),
      ],
      child: CoreNavigationListener(
        router: _router,
        onAuthenticated: () => unawaited(_sessionStart.onAuthenticated()),
        onLoggedOut: () => unawaited(_sessionEnd.signOut()),
        onRefreshUser: () => _userBloc.add(const UserEvent.refreshUser()),
        onNavigationError: (error, stackTrace) =>
            sl<Talker>().error('Navigation command failed', error, stackTrace),
        child: BlocSelector<UserBloc, UserState, String?>(
          selector: (state) => state.user?.id,
          builder: (context, userId) =>
              CurrentViewerScope(userId: userId, child: widget.child),
        ),
      ),
    ),
  );
}
