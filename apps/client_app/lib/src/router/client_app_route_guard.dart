import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_auth/client_auth.dart'
    show AuthPhoneRoute, RegistrationConsentsRoute;
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_profile/client_profile.dart'
    show ProfileWallRoute, RequestWallRoute;
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The one place that decides what a path does for a guest and for the
/// states that are not routes (BRQ-01 R18, S11, AC20, AC22).
///
/// - The sign-in flow and the registration (`ClientAuthPaths.signIn`,
///   `signUp`) are real routes of the root stack. They open for a guest, or
///   for a person whose session ended and whose stale user is still shown
///   ([sessionEnded]); that check comes before the account status, so a
///   suspended account whose session expired can sign in again. Opening one
///   removes the other and the deletion notice. A flow that is open, or whose
///   push is still running, is not opened twice, and a later step opened by
///   path (`/sign-in/code`) is refused.
/// - The deletion notice (`ClientProfilePaths.deletionNotice`) is a real
///   route for a guest only: it closes the sign-in and the registration and
///   opens above whatever the guest sees. A signed-in user never meets it.
/// - A guest who opens a profile or a request meets the registration wall; a
///   signed-in user drops that wall first, so Back leaves the page for the
///   screen the guest came from.
/// - A guest who reports meets the complaint channel.
/// - A guest who opens the chat or the event form is signed in first, with a
///   pending action that resumes after sign-in: the intent is written, then
///   `/sign-in` is pushed.
/// - A guest who blocks someone is signed in first; the in-app scanner needs
///   a signed-in user.
/// - Any other path is closed to a guest: it never builds its screen and
///   sends no request. The guest meets the sign-in flow instead, with the
///   Profile tab as the pending destination for the account pages (BRQ-01 R1,
///   S2, S11). Only the paths in [_guestPaths] stay open: the event page, the
///   private invitation, the complaint channel, the legal documents, the
///   onboarding and the walls.
/// - A suspended, banned, deletion-pending or deleted account has the
///   full-screen state instead of the app (BRQ-01 A19): every path is
///   refused, except the appeal chain and the legal documents of a suspended
///   or banned account (`x-allow-restricted-session`).
/// - The phone verification (`ClientAuthPaths.phoneVerification`) opens only
///   for a signed-in user whose phone is not verified yet (BRQ-01 R6, A12): a
///   guest and a verified user are refused.
/// - A page is never stacked on itself: a navigation to the route already on
///   top of its stack (same name, path, query and arguments), or to one whose
///   push the guard approved in the same frame, is refused. A double tap on a
///   card opens one page, and one Back leaves it.
class ClientAppRouteGuard extends AutoRouteGuard {
  ClientAppRouteGuard({
    required this.isSignedIn,
    required this.isPhoneVerified,
    required this.pendingWriter,
    this.accountStatus,
    this.sessionEnded,
    Future<void> Function()? nextFrame,
  }) : _nextFrame = nextFrame ?? _waitForFrame;

  /// The account status of the signed-in user; null for a guest or while
  /// unknown (treated as active).
  final UserStatus? Function()? accountStatus;

  final bool Function() isSignedIn;

  /// Whether the signed-in user's phone is verified (false for a guest).
  final bool Function() isPhoneVerified;

  /// Whether the session has ended and the stale user is still shown: the
  /// person may sign in again whatever the account status is. Null: never.
  final bool Function()? sessionEnded;
  final PendingIntentWriter pendingWriter;

  /// Completes after the next frame: by then a push that was approved is on
  /// the stack, or was refused or failed.
  final Future<void> Function() _nextFrame;

  /// The auth flows whose push the guard approved and that the stack does not
  /// show yet. Two pushes in the same turn both pass a check that only looks
  /// at the stack; this closes that gap, also for the two different flows.
  final Set<String> _pushing = {};

  /// The routes whose navigation the guard approved and that the stack may
  /// not show yet: a second navigation to the same route in that frame is a
  /// duplicate as well.
  final List<RouteMatch<dynamic>> _approved = [];

  static Future<void> _waitForFrame() async {
    final binding = WidgetsBinding.instance;
    final done = binding.endOfFrame;
    binding.scheduleFrame();
    await done;
  }

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final route = resolver.route;
    if (AuthFlowRoutes.isFlow(route.name)) {
      _onAuthFlow(resolver, router, route);
      return;
    }
    if (_stateReplacesApp(route) || _repeats(resolver, router, route)) {
      resolver.next(false);
      return;
    }
    _approve(route);
    final query = route.queryParams;
    final params = route.params;
    switch (route.path) {
      case ClientProfilePaths.deletionNotice:
        if (isSignedIn()) {
          resolver.next(false);
          return;
        }
        AuthFlowRoutes.close(router);
        resolver.next();
      case ClientProfilePaths.profileWall || ClientProfilePaths.requestWall:
        // The walls are for a guest; a signed-in user never sees one.
        resolver.next(!isSignedIn());
      case ClientProfilePaths.publicProfile:
        if (isSignedIn()) {
          router.removeWhere((r) => r.name == ProfileWallRoute.name);
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientProfilePaths.profileWallOf(params.getString('userId')),
          ),
        );
      case ClientProfilePaths.requestDetail:
        if (isSignedIn()) {
          router.removeWhere((r) => r.name == RequestWallRoute.name);
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientProfilePaths.requestWallOf(params.getString('requestId')),
          ),
        );
      case ClientSafetyPaths.reportForm:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientSafetyPaths.guestComplaintOf(
              kind: query.optString('kind') ?? ReportTargetKind.platform.name,
              targetId: query.optString('targetId'),
              subject: query.optString('subject'),
              authorId: query.optString('authorId'),
              authorName: query.optString('authorName'),
            ),
          ),
        );
      case ClientChatsPaths.chat:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          _signIn(
            router,
            PendingAction(
              type: PendingAction.openChatType,
              eventId: params.getString('eventId'),
            ),
          ),
        );
      case ClientEventsPaths.eventEditor:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          _signIn(
            router,
            const PendingAction(type: PendingAction.createEventType),
          ),
        );
      case ClientSafetyPaths.block:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(_signIn(router));
      case ClientAttendancePaths.scanner:
        resolver.next(isSignedIn());
      case ClientAuthPaths.phoneVerification:
        resolver.next(isSignedIn() && !isPhoneVerified());
      default:
        if (isSignedIn() || _guestMayOpen(route)) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(_guestWall(router, route));
    }
  }

  /// Whether [route] is already on top of [router]'s stack, or its push is
  /// still running. A re-evaluation of the stack is never a duplicate.
  bool _repeats(
    NavigationResolver resolver,
    StackRouter router,
    RouteMatch<dynamic> route,
  ) {
    if (resolver.isReevaluating) return false;
    final top = router.stack.lastOrNull?.routeData;
    if (top != null &&
        _isSameRoute(
          route,
          name: top.name,
          stringMatch: top.match,
          params: top.params,
          queryParams: top.queryParams,
          args: top.args,
        )) {
      return true;
    }
    return _approved.any(
      (approved) => _isSameRoute(
        route,
        name: approved.name,
        stringMatch: approved.stringMatch,
        params: approved.params,
        queryParams: approved.queryParams,
        args: approved.args,
      ),
    );
  }

  /// Remembers [route] until the next frame, when the stack shows it (or the
  /// navigation was refused further on).
  void _approve(RouteMatch<dynamic> route) {
    _approved.add(route);
    unawaited(_nextFrame().whenComplete(() => _approved.remove(route)));
  }

  /// The same page with the same content: name, resolved path, query and
  /// arguments (generated route arguments compare by value).
  static bool _isSameRoute(
    RouteMatch<dynamic> route, {
    required String name,
    required String stringMatch,
    required Parameters params,
    required Parameters queryParams,
    required Object? args,
  }) =>
      route.name == name &&
      route.stringMatch == stringMatch &&
      route.params == params &&
      route.queryParams == queryParams &&
      route.args == args;

  /// What a guest may open without signing in (BRQ-01 R1): the event page, a
  /// private invitation (restricted view, BRQ-07), the guest complaint
  /// channel, the legal documents (BRQ-14 AC5), the onboarding and the walls
  /// (handled in [onNavigation]).
  static final Set<String> _guestPaths = {
    ClientEventsPaths.eventPage,
    ClientEventsPaths.privateInvite,
    ClientSafetyPaths.guestComplaint,
    ClientPreferencesPaths.legalDocuments,
    ClientPreferencesPaths.legalDocument,
  };

  /// The account pages a guest reaches by a link: after sign-in the user
  /// lands on the Profile tab, where they open from.
  static final Set<String> _accountPaths = {
    ClientProfilePaths.myRequests,
    ClientProfilePaths.dataExport,
    ClientProfilePaths.deleteAccount,
    ClientProfilePaths.devices,
    ClientProfilePaths.commercial,
    ClientSafetyPaths.blockedUsers,
    ClientNotificationsPaths.settings,
  };

  /// The steps of the event form that follow `ClientEventsPaths.eventEditor`.
  static const Set<String> _createEventSteps = {
    EventPlacePickerRoute.name,
    EventPlaceDetailRoute.name,
    EventAddressSearchRoute.name,
  };

  /// Decisions, appeals and the legal documents stay open for a suspended or
  /// banned account.
  static final Set<String> _restrictedAllowed = {
    ClientSafetyPaths.appeal,
    ClientSafetyPaths.decision,
    ClientSafetyPaths.automatedDecision,
    ClientSafetyPaths.reportCase,
    ClientPreferencesPaths.legalDocuments,
    ClientPreferencesPaths.legalDocument,
  };

  /// A page opened over the whole app by its path. The steps inside a flow
  /// (`phone`, `code`, ...) have relative paths and are guarded by the flow
  /// that opens them; the root (`/`) holds the shell.
  static bool _isRootPage(RouteMatch<dynamic> route) =>
      route.path.startsWith('/') && route.path != '/';

  bool _guestMayOpen(RouteMatch<dynamic> route) =>
      !_isRootPage(route) ||
      _guestPaths.contains(route.path) ||
      route.name == OnboardingRoute.name;

  /// A signed-in account that is not active shows its full-screen state in
  /// place of the app (BRQ-01 A19).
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
  /// and the screen is never built. The gates of the sign-in itself (phone
  /// verification, risk acknowledgment) have no guest meaning and just
  /// refuse.
  Future<void> _guestWall(
    StackRouter router,
    RouteMatch<dynamic> route,
  ) async {
    if (route.path == ClientAuthPaths.riskAcknowledgment) return;
    if (_accountPaths.contains(route.path)) {
      await _signIn(
        router,
        const PendingDestination.tab(ClientMainTab.profile),
      );
    } else if (_createEventSteps.contains(route.name)) {
      await _signIn(
        router,
        const PendingAction(type: PendingAction.createEventType),
      );
    } else {
      await _signIn(router);
    }
  }

  /// Writes the intent, then opens the sign-in flow by its path.
  Future<void> _signIn(StackRouter router, [PendingIntent? intent]) async {
    if (intent != null) await pendingWriter.write(intent);
    unawaited(router.pushPath(ClientAuthPaths.signIn));
  }

  void _onAuthFlow(
    NavigationResolver resolver,
    StackRouter router,
    RouteMatch<dynamic> route,
  ) {
    final name = route.name;
    final canOpen = !isSignedIn() || (sessionEnded?.call() ?? false);
    if (_isLaterStep(route) ||
        !canOpen ||
        _pushing.isNotEmpty ||
        AuthFlowRoutes.isOpenAs(router, name)) {
      resolver.next(false);
      return;
    }
    AuthFlowRoutes.closeOthersOf(router, name);
    _pushing.add(name);
    unawaited(_nextFrame().whenComplete(() => _pushing.remove(name)));
    resolver.next();
  }

  /// The first steps of the flows: `/sign-in` and `/sign-up` themselves open
  /// them.
  static const Set<String> _firstSteps = {
    AuthPhoneRoute.name,
    RegistrationConsentsRoute.name,
  };

  /// A later step of a flow opened by its path (`/sign-in/code`,
  /// `/sign-up/profile`): it needs the arguments or the earlier steps the flow
  /// itself gives it. The router adds the first step to a match without one.
  static bool _isLaterStep(RouteMatch<dynamic> route) {
    final step = route.children?.firstOrNull;
    return step != null && !_firstSteps.contains(step.name);
  }
}
