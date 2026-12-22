import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/links/link_router.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart' show GlobalKey;
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The objects of the session that outlive a widget or that several scopes
/// need: the root router with its guard, the route entry transitions that hold
/// input while a route enters, the incoming links, the key of the pending
/// action listener. The guard reads the
/// one held user (`WatchCurrentUserUseCase`) and the session phase
/// (`WatchSessionPhaseUseCase`) through closures, so the guard, the widget
/// tree and the screens always read the same state. Nothing is registered
/// from a widget.
///
/// The router closes with the container, after the
/// scopes that use them are gone.
@module
abstract class AppSessionModule {
  /// Reaches the `PendingIntentListener` that `AppOverlays` builds, so the
  /// session start can resume the intent.
  @lazySingleton
  GlobalKey<PendingIntentListenerState> get pendingIntentListenerKey =>
      GlobalKey<PendingIntentListenerState>();

  @LazySingleton(dispose: disposeRouter)
  ClientAppRouter router(
    WatchCurrentUserUseCase currentUser,
    WatchSessionPhaseUseCase sessionPhase,
    SavePendingIntentUseCase savePendingIntent,
  ) => ClientAppRouter(
    browserSignIn: sl.isRegistered<KeycloakConfig>(),
    routeGuard: ClientAppRouteGuard(
      isSignedIn: () => currentUser.current.user != null,
      isPhoneVerified: () => currentUser.current.user?.isVerified ?? false,
      accountStatus: () => currentUser.current.user?.status,
      sessionEnded: () => sessionPhase.current.sessionEnded,
      saveIntent: (intent) async {
        await savePendingIntent(intent);
      },
    ),
  );

  /// Holds pointers while a route enters, for every navigator of the app.
  @lazySingleton
  RouteEntryTransitions get routeEntryTransitions => RouteEntryTransitions();

  @lazySingleton
  IncomingLinks incomingLinks(ClientAppRouter router, Talker talker) =>
      IncomingLinks(
        router: LinkRouter.brand(),
        open: (path) => unawaited(router.pushPath(path)),
        onError: (error, stackTrace) =>
            talker.error('Link not opened', error, stackTrace),
      );
}

/// Closes the router with the container.
void disposeRouter(ClientAppRouter router) => router.dispose();
