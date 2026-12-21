import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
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
/// need: the root router with its guard, the route entry transitions that hold
/// input while a route enters, the incoming links, the pending actions and
/// the tab a resumed action asks for. All read the one held user
/// (`WatchCurrentUserUseCase`), so the guard of the container, the widget
/// tree and the screens always read the same user. Nothing is registered
/// from a widget.
///
/// The router and the requested tab close with the container, after the
/// scopes that use them are gone.
///
/// The guard asks the session phase whether the session ended
/// (`WatchSessionPhaseUseCase`); `SessionScope` and the `SessionListener` move
/// the phase on.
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
          sessionEnded: () =>
              sl<WatchSessionPhaseUseCase>().current.sessionEnded,
        ),
      ),
      dispose: (router) => router.dispose(),
    )
    // Holds pointers while a route enters, for every navigator of the app.
    ..registerLazySingleton<RouteEntryTransitions>(RouteEntryTransitions.new)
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
    );
}
