import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockStackRouter extends Mock implements StackRouter {}

/// What the guard calls to save the intent of a guest.
abstract class SaveIntent {
  Future<void> call(PendingIntent intent);
}

class MockSaveIntent extends Mock implements SaveIntent {}

class MockRouteData extends Mock implements RouteData<dynamic> {}

class FakeRouteData extends Fake implements RouteData<dynamic> {
  FakeRouteData(this.name, [RouteMatch<dynamic>? route])
    : match = route?.stringMatch ?? '',
      params = route?.params ?? const Parameters({}),
      queryParams = route?.queryParams ?? const Parameters({}),
      args = route?.args;

  @override
  final String name;

  @override
  final String match;

  @override
  final Parameters params;

  @override
  final Parameters queryParams;

  @override
  final Object? args;
}

class FakeAutoRoutePage extends Fake implements AutoRoutePage<dynamic> {
  FakeAutoRoutePage(String name, [RouteMatch<dynamic>? route])
    : routeData = FakeRouteData(name, route);

  @override
  final RouteData<dynamic> routeData;
}

/// A real [ClientAppRouter] and [ClientAppRouteGuard] with a mocktail
/// [StackRouter] for what the guard pushes and removes, so a test navigates by
/// path and reads what the guard did without building any screen.
///
/// The mock stack is a list of route names ([openRoutes]): the guard reads it
/// and removes from it. A frame passes when the test calls [endFrame].
class PathNavigationHarness {
  PathNavigationHarness({this.signedIn = false}) {
    registerFallbackValue(const PendingAction(type: 'fallback'));
    registerFallbackValue((RouteData<dynamic> _) => true);
    when(() => saveIntent(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.single as PendingIntent);
      signInPushedAtWrite.add(signInPushed);
    });
    when(() => stack.stack).thenAnswer(
      (_) => [
        for (final name in openRoutes)
          FakeAutoRoutePage(name, _navigatedMatches[name]),
      ],
    );
    when(() => stack.pushPath<Object?>(any())).thenAnswer((invocation) async {
      pushedPaths.add(invocation.positionalArguments.single as String);
      return null;
    });
    when(() => stack.removeWhere(any())).thenAnswer((invocation) {
      final test =
          invocation.positionalArguments.single
              as bool Function(RouteData<dynamic>);
      openRoutes.removeWhere((name) => test(FakeRouteData(name)));
      return true;
    });
    guard = ClientAppRouteGuard(
      isSignedIn: () => signedIn,
      isPhoneVerified: () => false,
      saveIntent: saveIntent.call,
      accountStatus: () => status,
      sessionEnded: () => sessionEnded,
      nextFrame: () {
        final frame = Completer<void>();
        frames.add(frame);
        return frame.future;
      },
    );
    router = ClientAppRouter(routeGuard: guard);
    addTearDown(router.dispose);
  }

  bool signedIn;

  /// Whether the session has ended and the stale user is still shown.
  bool sessionEnded = false;

  /// The account status of the signed-in user; null: active.
  UserStatus? status;

  final MockSaveIntent saveIntent = MockSaveIntent();

  /// What the guard pushes or removes on the stack.
  final MockStackRouter stack = MockStackRouter();

  late final ClientAppRouteGuard guard;
  late final ClientAppRouter router;

  /// The names of the routes on the mock root stack, bottom first.
  final List<String> openRoutes = [];

  /// The last match [navigate] put on the stack under each name: its path,
  /// query and arguments, which the guard compares with a new navigation.
  final Map<String, RouteMatch<dynamic>> _navigatedMatches = {};

  /// The frames the guard waits for; [endFrame] completes them.
  final List<Completer<void>> frames = [];

  /// The intents the guard wrote, in order.
  final List<PendingIntent> written = [];

  /// The paths the guard pushed, in order.
  final List<String> pushedPaths = [];

  /// For each write: whether `/sign-in` was already pushed by then.
  final List<bool> signInPushedAtWrite = [];

  /// Whether the guard pushed `/sign-in`.
  bool get signInPushed =>
      pushedPaths.any((path) => path.startsWith(ClientAuthPaths.signIn));

  /// The route [path] resolves to on the app router, or fails the test.
  RouteMatch<dynamic> match(String path) {
    final matches = router.matcher.match(path);
    expect(matches, isNotEmpty, reason: '$path does not resolve');
    return matches?.first ?? (throw StateError('$path does not resolve'));
  }

  /// Runs [path] through the guard; `true` when the navigation continues.
  /// A route the guard lets through is put on the mock stack, as the router
  /// would, so the next navigation sees it.
  Future<bool> navigate(String path) async {
    final completer = Completer<ResolverResult>();
    final route = match(path);
    final resolver = NavigationResolver(router, completer, route);
    guard.onNavigation(resolver, stack);
    final result = await completer.future;
    await pumpEventQueue();
    if (result.continueNavigation) {
      openRoutes.add(route.name);
      _navigatedMatches[route.name] = route;
    }
    return result.continueNavigation;
  }

  /// A frame ends: the guard forgets the pushes it was waiting for.
  Future<void> endFrame() async {
    for (final frame in frames) {
      if (!frame.isCompleted) frame.complete();
    }
    await pumpEventQueue();
  }
}
