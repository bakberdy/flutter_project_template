import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/session_end_coordinator.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart' show GlobalKey, ValueNotifier;
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

/// The name of the [ValueNotifier] that holds the main tab the shell is asked
/// to select (null when none is waiting). The shell takes the request when it
/// appears, so a request made before the shell exists is kept.
const requestedTabName = 'requestedTab';

/// The objects of the session that outlive a widget or that several scopes
/// need: the root router with its guard, the gate that holds input while a
/// route enters, the incoming links, the gate, the pending actions and the tab
/// a resumed action asks for. All read the one held user
/// (`WatchCurrentUserUseCase`), so the gate of the container, the gate of the
/// widget tree and the screens always read the same user. Nothing is registered
/// from a widget.
///
/// The router and the requested tab close with the container, after the
/// scopes that use them are gone.
///
/// [SessionEndCoordinator] is here only because the guard asks it whether the
/// session ended, and it needs the router the guard belongs to: the guard
/// reads it lazily, at the first path it decides. `SessionScope` binds it and
/// disposes it.
void registerSessionObjects(GetIt sl) {
  sl
    ..registerLazySingleton<ValueNotifier<ClientMainTab?>>(
      () => ValueNotifier(null),
      instanceName: requestedTabName,
      dispose: (requested) => requested.dispose(),
    )
    // Reaches the `PendingIntentListener` that `AppOverlays` builds, so the
    // session start can resume the intent.
    ..registerLazySingleton<GlobalKey<PendingIntentListenerState>>(
      GlobalKey<PendingIntentListenerState>.new,
    )
    ..registerLazySingleton<ClientAppRouter>(
      () => ClientAppRouter(
        routeGuard: ClientAppRouteGuard(
          isSignedIn: () => sl<WatchCurrentUserUseCase>().current.user != null,
          isPhoneVerified: () =>
              sl<WatchCurrentUserUseCase>().current.user?.isVerified ?? false,
          saveIntent: (intent) async {
            await sl<SavePendingIntentUseCase>()(intent);
          },
          accountStatus: () =>
              sl<WatchCurrentUserUseCase>().current.user?.status,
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
        currentUser: () => sl<RefreshCurrentUserUseCase>().settled(),
        openPath: (path) async {
          final verified = await sl<ClientAppRouter>().pushPath<bool>(path);
          // The refreshed user is awaited, so the next gate call sees the
          // verified phone.
          if (verified ?? false) {
            await sl<RefreshCurrentUserUseCase>().settled(refresh: true);
          }
          return verified;
        },
      ),
    )
    ..registerLazySingleton<SessionEndCoordinator>(
      () => SessionEndCoordinator(
        watchUser: sl<WatchCurrentUserUseCase>(),
        refreshUser: sl<RefreshCurrentUserUseCase>(),
        logOut: sl<LogOutUseCase>(),
        router: sl<ClientAppRouter>(),
        context: () => sl<ClientAppRouter>().navigatorKey.currentContext,
        restrictionHolder: sl<AccountRestrictionHolder>(),
        forgetIntent: () async {
          sl<ValueNotifier<ClientMainTab?>>(instanceName: requestedTabName)
                  .value =
              null;
          await sl<ClearPendingIntentUseCase>()(const NoParams());
        },
        closePages: sl<ClientAppRouter>().popUntilRoot,
      ),
      dispose: (coordinator) => coordinator.dispose(),
    );
}
