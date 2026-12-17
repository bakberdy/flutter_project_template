import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/pending_actions.dart';
import 'package:client_app/src/session/session_end_coordinator.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The objects of the session that outlive a widget or that several scopes
/// need (BRQ-01 R6, S2, S8, A18): the root router with its guard, the gate
/// that holds input while a route enters, the incoming links, the two gates,
/// the pending actions with their five handlers and the tab a resumed action
/// asks for. All are lazy singletons over the one `UserBloc`, so the gate of
/// the container, the gate of the widget tree and the screens always read the
/// same user. Nothing is registered from a widget.
///
/// The router and the tab selection close with the container, after the
/// scopes that use them are gone.
///
/// [SessionEndCoordinator] is here only because the guard asks it whether the
/// session ended, and it needs the router the guard belongs to: the guard
/// reads it lazily, at the first path it decides. `SessionScope` binds it and
/// disposes it.
///
/// A `BeforeFirstJoinGate` that a test already registered stays in place.
void registerSessionObjects(GetIt sl) {
  sl
    ..registerLazySingleton<PendingTabSelection>(
      PendingTabSelection.new,
      dispose: (selection) => selection.dispose(),
    )
    ..registerLazySingleton<PendingActionRegistry>(() {
      final registry = PendingActionRegistry();
      registerPendingActions(registry);
      return registry;
    })
    ..registerLazySingleton<ClientAppRouter>(
      () => ClientAppRouter(
        routeGuard: ClientAppRouteGuard(
          isSignedIn: () => sl<UserBloc>().state.user != null,
          isPhoneVerified: () => sl<UserBloc>().state.user?.isVerified ?? false,
          pendingWriter: sl<PendingIntentWriter>(),
          accountStatus: () => sl<UserBloc>().state.user?.status,
          sessionEnded: () => sl<SessionEndCoordinator>().sessionEnded,
        ),
      ),
      dispose: (router) => router.dispose(),
    )
    // Holds pointers while a route enters, for every navigator of the app.
    ..registerLazySingleton<RouteEntryInputGate>(RouteEntryInputGate.new)
    ..registerLazySingleton<IncomingLinks>(
      () => IncomingLinks(
        router: LinkRouter.brand(),
        open: (path) => unawaited(sl<ClientAppRouter>().pushPath(path)),
        onError: (error, stackTrace) =>
            sl<Talker>().error('Link not opened', error, stackTrace),
      ),
    )
    ..registerLazySingleton<PhoneVerificationGate>(
      () => ClientPhoneVerificationGate(
        currentUser: () => settledUser(sl<UserBloc>()),
        openPath: (path) async {
          final verified = await sl<ClientAppRouter>().pushPath<bool>(path);
          // The refreshed user is awaited, so the next gate call sees the
          // verified phone.
          if (verified ?? false) {
            await settledUser(sl<UserBloc>(), refresh: true);
          }
          return verified;
        },
      ),
    )
    ..registerLazySingleton<PendingIntentCoordinator>(
      () => PendingIntentCoordinator(
        handlers: sl<PendingActionRegistry>(),
        openPath: (path) => unawaited(sl<ClientAppRouter>().pushPath(path)),
        selectTab: sl<PendingTabSelection>().request,
        dropTab: sl<PendingTabSelection>().take,
        context: () => sl<ClientAppRouter>().navigatorKey.currentContext,
      ),
    )
    ..registerLazySingleton<SessionEndCoordinator>(
      () => SessionEndCoordinator(
        userBloc: sl<UserBloc>(),
        router: sl<ClientAppRouter>(),
        context: () => sl<ClientAppRouter>().navigatorKey.currentContext,
        restrictionHolder: sl<AccountRestrictionHolder>(),
        forgetIntent: sl<PendingIntentCoordinator>().clear,
        closePages: sl<ClientAppRouter>().popUntilRoot,
      ),
      dispose: (coordinator) => coordinator.dispose(),
    );
  // The publication of an event runs the checks before a first publication
  // through the same gate as the join (Story 105.4).
  if (!sl.isRegistered<BeforeFirstJoinGate>()) {
    sl.registerLazySingleton<BeforeFirstJoinGate>(
      () => ClientBeforeFirstJoinGate(
        EnsureBeforeFirstJoinUseCase(
          phoneGate: sl<PhoneVerificationGate>(),
          getState: sl<GetRiskAcknowledgmentUseCase>(),
          prompt: ClientRiskAcknowledgmentPrompt(
            openPath: (path) => sl<ClientAppRouter>().pushPath<bool>(path),
          ),
        ),
      ),
    );
  }
}
