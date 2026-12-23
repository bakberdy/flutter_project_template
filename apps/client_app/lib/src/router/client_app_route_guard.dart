import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:shared/shared.dart';

/// The one place that decides what a path does for a guest and for the
/// states that are not routes.
///
/// - The sign-in flow (`ClientAuthPaths.signIn`) is a real route of the root
///   stack. It opens for a guest, or for a person whose session ended and whose
///   stale user is still shown ([sessionEnded]); that check comes before the
///   account status, so a suspended account whose session expired can sign in
///   again. Opening it removes the deletion notice. A flow that is open is not
///   opened twice.
/// - The deletion notice (`ClientProfilePaths.deletionNotice`) is a real
///   route for a guest only: it closes the sign-in and opens above whatever
///   the guest sees. A signed-in user never meets it.
/// - Any other root path is closed to a guest: it never builds its screen and
///   sends no request. The guest meets the sign-in flow instead, with the
///   Profile tab as the pending destination for the account pages. Only the
///   paths in [_guestPaths] stay open: the legal documents.
/// - A suspended, banned, deletion-pending or deleted account has the
///   full-screen state instead of the app: every path is refused, except the
///   legal documents of a suspended or banned account.
/// - A page is never stacked on itself: a navigation to the route already on
///   top of its stack (same name, path, query and arguments) is refused. A
///   double tap on a card opens one page, and one Back leaves it.
///
/// It keeps nothing: who is signed in comes from its closures, and what is
/// open from the router's stack.
class ClientAppRouteGuard extends AutoRouteGuard {
  ClientAppRouteGuard({
    required this.isSignedIn,
    required this.saveIntent,
    this.accountStatus,
    this.sessionEnded,
  });

  /// The account status of the signed-in user; null for a guest or while
  /// unknown (treated as active).
  final UserStatus? Function()? accountStatus;

  final bool Function() isSignedIn;

  /// Whether the session has ended and the stale user is still shown: the
  /// person may sign in again whatever the account status is. Null: never.
  final bool Function()? sessionEnded;

  /// Saves what the guest was heading to before the sign-in flow opens.
  final Future<void> Function(PendingIntent intent) saveIntent;

  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    // The router puts an approved route on its stack within the turn that
    // approved it, so one turn later the stack shows every earlier push. The
    // first route has none before it and must not wait.
    if (router.stack.isNotEmpty && !resolver.isReevaluating) {
      await Future<void>.delayed(Duration.zero);
    }
    final route = resolver.route;
    if (AuthFlowRoutes.isFlow(route.name)) {
      _onAuthFlow(resolver, router, route);
      return;
    }
    if (_stateReplacesApp(route) || _repeats(resolver, router, route)) {
      resolver.next(false);
      return;
    }
    switch (route.path) {
      case ClientProfilePaths.deletionNotice:
        if (isSignedIn()) {
          resolver.next(false);
          return;
        }
        AuthFlowRoutes.close(router);
        resolver.next();
      default:
        if (isSignedIn() || _guestMayOpen(route)) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(_guestWall(router, route));
    }
  }

  /// Whether [route] is the page on top of [router]'s stack, with the same
  /// content: name, resolved path, query and arguments (generated route
  /// arguments compare by value). A re-evaluation of the stack is never a
  /// duplicate.
  bool _repeats(
    NavigationResolver resolver,
    StackRouter router,
    RouteMatch<dynamic> route,
  ) {
    if (resolver.isReevaluating) return false;
    final top = router.stack.lastOrNull?.routeData;
    return top != null &&
        route.name == top.name &&
        route.stringMatch == top.match &&
        route.params == top.params &&
        route.queryParams == top.queryParams &&
        route.args == top.args;
  }

  /// What a guest may open without signing in: the legal documents.
  static final Set<String> _guestPaths = {
    ClientPreferencesPaths.legalDocuments,
    ClientPreferencesPaths.legalDocument,
  };

  /// The account pages a guest reaches by a link: after sign-in the user
  /// lands on the Profile tab, where they open from.
  static final Set<String> _accountPaths = {
    ClientAuthPaths.changePassword,
    ClientAuthPaths.changeEmail,
    ClientProfilePaths.dataExport,
    ClientProfilePaths.deleteAccount,
    ClientProfilePaths.devices,
    ClientNotificationsPaths.settings,
  };

  /// The legal documents stay open for a suspended or banned account.
  static final Set<String> _restrictedAllowed = {
    ClientPreferencesPaths.legalDocuments,
    ClientPreferencesPaths.legalDocument,
  };

  /// A page opened over the whole app by its path. The page inside the sign-in
  /// flow has a relative path and are guarded by the flow
  /// that opens it; the root (`/`) holds the shell.
  static bool _isRootPage(RouteMatch<dynamic> route) =>
      route.path.startsWith('/') && route.path != '/';

  bool _guestMayOpen(RouteMatch<dynamic> route) =>
      !_isRootPage(route) || _guestPaths.contains(route.path);

  /// A signed-in account that is not active shows its full-screen state in
  /// place of the app.
  bool _stateReplacesApp(RouteMatch<dynamic> route) {
    if (!isSignedIn() || !_isRootPage(route)) return false;
    final status = accountStatus?.call() ?? UserStatus.active;
    return switch (status) {
      UserStatus.active => false,
      UserStatus.suspended || UserStatus.banned => !_restrictedAllowed.contains(
        route.path,
      ),
      UserStatus.deletionRequested || UserStatus.deleted => true,
    };
  }

  /// A guest opened a path that needs an account: the sign-in flow opens
  /// and the screen is never built.
  Future<void> _guestWall(
    StackRouter router,
    RouteMatch<dynamic> route,
  ) async {
    if (_accountPaths.contains(route.path)) {
      await _signIn(
        router,
        const PendingDestination.tab(ClientMainTab.profile),
      );
    } else {
      await _signIn(router);
    }
  }

  /// Writes the intent, then opens the sign-in flow by its path.
  Future<void> _signIn(StackRouter router, [PendingIntent? intent]) async {
    if (intent != null) await saveIntent(intent);
    unawaited(router.pushPath(ClientAuthPaths.signIn));
  }

  void _onAuthFlow(
    NavigationResolver resolver,
    StackRouter router,
    RouteMatch<dynamic> route,
  ) {
    final name = route.name;
    final canOpen = !isSignedIn() || (sessionEnded?.call() ?? false);
    if (!canOpen || AuthFlowRoutes.isOpenAs(router, name)) {
      resolver.next(false);
      return;
    }
    AuthFlowRoutes.closeOthersOf(router, name);
    resolver.next();
  }
}
