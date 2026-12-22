import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_paths.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_route_meta.dart';
import 'package:client_app/src/session/root_navigation_screen.dart';
import 'package:client_app/src/session/splash_screen.dart';
import 'package:client_app/src/shell/main_navigation_screen.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_home/client_home.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';

part 'client_app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAppRouter extends RootStackRouter {
  ClientAppRouter({required this.routeGuard, this.browserSignIn = false});

  /// Whether people sign in on the page of a provider in the browser
  /// (Keycloak). Its flow replaces the app's own sign-in, registration and
  /// phone verification.
  final bool browserSignIn;

  /// Decides what a path does for a guest, for a signed-in user and for the
  /// auth routes (see [ClientAppRouteGuard]).
  final ClientAppRouteGuard routeGuard;

  @override
  List<AutoRouteGuard> get guards => [routeGuard];

  @override
  List<AutoRoute> get routes => [
    // Over the whole app, pushed by the phone verification gate.
    if (!browserSignIn) ...clientAuthPhoneVerificationRoutes,
    // Opened by path (`ClientNotificationsPaths`).
    ...clientNotificationsRoutes,
    // Account pages opened by path (`ClientProfilePaths`).
    ...clientProfilePublicRoutes,
    // Over the whole app, opened by `client_profile` itself.
    ...clientProfileOverlayRoutes,
    // Over the whole app, opened by path (`ClientPreferencesPaths`): the legal
    // documents, for guests and users.
    ...clientPreferencesLegalRoutes,
    // The sign-in flow and the registration (`ClientAuthPaths.signIn`,
    // `signUp`): real root routes above whatever the person sees.
    ...browserSignIn ? clientAuthBrowserFlowRoutes : clientAuthFlowRoutes,
    AutoRoute(
      page: RootNavigationRoute.page,
      path: ClientAppPaths.root,
      initial: true,
      children: [
        AutoRoute(page: SplashRoute.page, path: ClientAppPaths.splash),
        ...clientProfileRootRoutes,
        // Home · Notifications · Profile, in the order of `ClientMainTab`.
        AutoRoute(
          page: MainNavigationRoute.page,
          path: ClientAppPaths.home,
          children: [
            AutoRoute(
              page: HomeTabRoute.page,
              path: ClientAppPaths.tabStart,
              initial: true,
              meta: const {ClientAppRouteMeta.showBottomNav: true},
            ),
            AutoRoute(
              page: NotificationsTabRoute.page,
              path: ClientAppPaths.notifications,
              meta: const {ClientAppRouteMeta.showBottomNav: true},
            ),
            AutoRoute(
              page: ProfileTabRoute.page,
              path: ClientAppPaths.profile,
              meta: const {ClientAppRouteMeta.showBottomNav: true},
              children: [
                AutoRoute(
                  page: UserProfileRoute.page,
                  path: ClientAppPaths.tabStart,
                  initial: true,
                  meta: const {ClientAppRouteMeta.showBottomNav: true},
                ),
                ...clientProfileTabRoutes,
                ...clientPreferencesRoutes,
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}
