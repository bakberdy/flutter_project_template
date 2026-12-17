import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/loading_button_expectations.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The name of the route that answers every path the routes under test do
/// not contain.
const String clientTestUnknownRouteName = 'ClientTestUnknownRoute';

const _unknownPage = PageInfo(
  clientTestUnknownRouteName,
  builder: _buildUnknownPage,
);

Widget _buildUnknownPage(RouteData<dynamic> _) => const SizedBox.shrink();

/// The root router the screens under test run in: the real routes of one or
/// more modules plus a catch-all, with a guard that records every
/// navigation. The real app router and its guard (the auth walls, the
/// sign-in and sign-up routes) are tested in `apps/client_app`; here the
/// guard only records and, for the paths the app opens as pages of its own
/// (`/sign-in`, `/sign-up`, `/deletion-notice`) or that the routes under test
/// do not contain, answers without opening anything, so the screen under test
/// stays on top.
class ClientTestRootRouter extends RootStackRouter {
  ClientTestRootRouter(this.moduleRoutes, this._owner);

  final List<AutoRoute> moduleRoutes;
  final ClientTestRouter _owner;

  @override
  List<AutoRoute> get routes => [
    ...moduleRoutes,
    AutoRoute(page: _unknownPage, path: '*'),
  ];

  @override
  List<AutoRouteGuard> get guards => [_RecordingGuard(_owner)];
}

class _RecordingGuard extends AutoRouteGuard {
  const _RecordingGuard(this._owner);

  final ClientTestRouter _owner;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final route = resolver.route;
    final path = Uri(
      path: '/${route.stringMatch}'.replaceAll('//', '/'),
      queryParameters: route.queryParams.rawMap.isEmpty
          ? null
          : {
              for (final entry in route.queryParams.rawMap.entries)
                entry.key: '${entry.value}',
            },
    ).toString();
    if (!_owner.recording) {
      resolver.next();
      return;
    }
    _owner.pushedPaths.add(path);
    final openedByTheApp =
        route.path == ClientAuthPaths.signIn ||
        route.path == ClientAuthPaths.signUp ||
        route.path == ClientProfilePaths.deletionNotice;
    resolver.next(
      !openedByTheApp && route.name != clientTestUnknownRouteName,
    );
  }
}

/// A [PendingIntentWriter] that remembers what a screen wrote.
class RecordingPendingIntentWriter implements PendingIntentWriter {
  /// The intents written, oldest first.
  final List<PendingIntent> written = [];

  @override
  Future<void> write(PendingIntent intent) async => written.add(intent);
}

/// An [AccountDeletionHandler] that remembers the deletion dates it was told.
class RecordingAccountDeletionHandler implements AccountDeletionHandler {
  final List<DateTime> dueDates = [];

  @override
  Future<void> onDeletionRequested(DateTime dueOn) async => dueDates.add(dueOn);
}

/// What a screen asked the shell to do, and what the shell answers.
///
/// Returned by `pumpClientRoutes`. Read the lists after a tap; set the
/// answers before it.
///
/// ```dart
/// final shell = await pumpClientRoutes(tester, routes: ..., path: ...);
/// await tester.tap(find.byType(DsButton));
/// await tester.pump();
/// expect(shell.signInRequested, isTrue);
/// expect(shell.pendingIntents.single, isA<PendingAction>());
/// ```
class ClientTestRouter {
  ClientTestRouter({
    required List<AutoRoute> routes,
    required this.userBloc,
    required this.viewerSession,
    required this.coreNavigation,
  }) {
    root = ClientTestRootRouter(routes, this);
  }

  /// The real root router (`context.router` of the screens resolves to it
  /// or to a nested router below it).
  late final ClientTestRootRouter root;

  /// The real `UserBloc` the screens read (the viewer as the app sees it).
  final UserBloc userBloc;

  /// The viewer the fakes answer for.
  final ClientViewerSession viewerSession;

  /// The real `CoreNavigationBloc` of the shell; read its `state` to see the
  /// commands a screen sent (authenticated, logged out, refresh user).
  final CoreNavigationBloc coreNavigation;

  /// Whether navigations are recorded: false while the first screen opens.
  bool recording = false;

  /// Every path a screen asked the shell to open (`router.pushPath`,
  /// `navigatePath`, `replacePath`, `context.startSignIn`...), oldest first,
  /// with its query (`/sign-in?mode=register`). A path the routes under test
  /// do not contain is recorded too and answered without opening anything.
  final List<String> pushedPaths = [];

  /// The pending intents screens wrote before asking for sign-in, oldest
  /// first (what the app saves to resume after sign-in).
  final RecordingPendingIntentWriter pendingIntentWriter =
      RecordingPendingIntentWriter();

  /// The deletion dates the delete-account flow handed to the shell.
  final RecordingAccountDeletionHandler accountDeletion =
      RecordingAccountDeletionHandler();

  /// The handlers of the pending actions; empty (the real app registers them
  /// in `registerPendingActions`). Register one to test a resume.
  final PendingActionRegistry pendingActions = PendingActionRegistry();

  /// Scroll-to-top signal of the main tabs; `reselect()` simulates a tap on
  /// the active tab.
  final MainTabReselection tabReselection = MainTabReselection();

  /// The intents written, oldest first.
  List<PendingIntent> get pendingIntents => pendingIntentWriter.written;

  /// The deletion dates handed to the shell.
  List<DateTime> get deletionsRequested => accountDeletion.dueDates;

  /// The recorded paths that are the sign-in or registration wall.
  List<String> get authRequests => [
    for (final path in pushedPaths)
      if (_isAuthPath(path)) path,
  ];

  /// A screen asked for the sign-in flow.
  bool get signInRequested => authRequests.any(
    (path) => !path.startsWith(ClientAuthPaths.signUp) && !_registers(path),
  );

  /// A screen asked for the registration flow (`/sign-up` or
  /// `/sign-in?mode=register`).
  bool get registrationRequested => authRequests.any(
    (path) => path.startsWith(ClientAuthPaths.signUp) || _registers(path),
  );

  /// Whether the registration wall or sign-in was requested at all.
  bool get authWallRequested => authRequests.isNotEmpty;

  /// How many times the phone verification was offered.
  int phoneVerificationPrompts = 0;

  /// What the phone verification answers: verified (true, and the viewer's
  /// phone becomes verified), cancelled (false) or dismissed (null).
  bool? phoneVerificationAnswer = true;

  /// The kinds of risk acknowledgment that were offered, oldest first.
  final List<AcknowledgmentKind> riskAcknowledgmentPrompts = [];

  /// What the risk acknowledgment answers: accepted (true, and the viewer's
  /// acknowledgment becomes current), declined (false) or dismissed (null).
  bool? riskAcknowledgmentAnswer = true;

  /// The checks before a first join or publication, as the app runs them:
  /// the real gate, the phone check and the risk acknowledgment, over the
  /// answers above. Set by `pumpClientRoutes`.
  late BeforeFirstJoinGate beforeFirstJoinGate;

  /// The real phone verification gate over the answer above.
  late PhoneVerificationGate phoneVerificationGate;

  /// Makes the real `UserBloc` read the viewer again and pumps until it has
  /// answered: use it after `ClientFakeEnvironment.setViewer` changed the
  /// viewer while a screen is on the screen.
  Future<void> refreshViewer(WidgetTester tester) async {
    userBloc.add(const UserEvent.refreshUser());
    await settleClient(tester);
  }

  static bool _isAuthPath(String path) =>
      path.startsWith(ClientAuthPaths.signIn) ||
      path.startsWith(ClientAuthPaths.signUp);

  static bool _registers(String path) =>
      Uri.parse(path).queryParameters['mode'] == SignInMode.register.name;

  /// Releases the router; `pumpClientRoutes` registers it for tear-down.
  void dispose() => root.dispose();
}
