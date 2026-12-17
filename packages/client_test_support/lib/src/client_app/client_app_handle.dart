import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:client_test_support/src/client_events/event_editor/forwarding_before_first_join_gate.dart';
import 'package:client_test_support/src/testing/client_fake_environment.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

/// The phone the shell tests run on (360 x 800).
const Size clientAppPhoneSize = Size(360, 800);

/// A running real `App` on the fake environment.
class ClientAppHandle {
  ClientAppHandle._(this.tester, this.environment);

  final WidgetTester tester;
  final ClientFakeEnvironment environment;

  /// The real root router of the app (the real `ClientAppRouter` with the
  /// real `ClientAppRouteGuard`).
  RootStackRouter get router {
    final navigator = find.byType(Navigator).evaluate().first;
    return AutoRouter.of(navigator).root;
  }

  /// Opens [path] as the platform or a screen would (`pushPath`), then lets
  /// the app settle on the fake clock.
  Future<void> open(String path) async {
    await tester.runAsync(() async {});
    router.pushPath(path).ignore();
    await settleApp(tester);
  }

  /// Lets the app settle on the fake clock (never `pumpAndSettle`).
  Future<void> settle() => settleApp(tester);

  /// The active route chain, outermost first (for example
  /// `RootNavigationRoute, MainNavigationRoute, FeedTabRoute`).
  List<String> get routeChain => [
    for (final segment in router.currentSegments) segment.name,
  ];

  /// Whether the route named [name] is on the active chain.
  bool shows(String name) => routeChain.contains(name);

  /// The names of the routes on the root stack, bottom first.
  List<String> get rootStack => [
    for (final page in router.stack) page.routeData.name,
  ];

  /// The name of the topmost route of the root stack.
  String? get topRoute => router.topRoute.name;
}

/// The camera plugin of the QR scanner (`mobile_scanner`) has no
/// implementation in a widget test: its channels answer "camera permission
/// denied", so the scanner screen opens on its own no-camera state.
void mockCameraPlugin(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  const names = [
    'dev.steenbakker.mobile_scanner/scanner/method',
    'dev.steenbakker.mobile_scanner/scanner/event',
    'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
  ];
  for (final name in names) {
    messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
      // `state`: 0 undetermined, 1 authorized, 2 denied.
      if (call.method == 'state') return 2;
      return null;
    });
  }
  addTearDown(() {
    for (final name in names) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });
}

/// The tile cache of the map on an event page asks the platform for the cache
/// folder (`path_provider`), which a widget test does not have: the plugin
/// answers with the system temp folder.
void mockPathProviderPlugin(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  messenger.setMockMethodCallHandler(channel, (call) async {
    return Directory.systemTemp.path;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// Timed pumps: a snackbar, a spinner or a retry loop never settles.
Future<void> settleApp(WidgetTester tester, {int seconds = 2}) async {
  for (var i = 0; i < seconds * 4; i++) {
    // The token storage and the local stores answer on the real clock (a
    // platform channel mock); give them a moment before each frame.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Starts the real app (`App`, passed as [app] by the test because this
/// package never imports the app) on a fake environment for [viewer], at
/// [size], system [locale] and [textScale].
///
/// The guest onboarding is marked done unless [onboarding] is true. The
/// system locale and the text scale are reset after the test. [initialLink]
/// is a link that starts the app (a cold start from an app link).
///
/// [registerApp] registers what the app adds to the container (its session
/// objects, `registerSessionObjects`), as `configureDependencies` does. The
/// forwarding join gate of the screen tests is dropped first, so the app's
/// own gate is the one the use cases read.
Future<ClientAppHandle> pumpClientApp(
  WidgetTester tester, {
  required Widget app,
  required void Function(GetIt sl) registerApp,
  ClientViewer viewer = ClientViewer.guest,
  Locale locale = const Locale('en'),
  Size size = clientAppPhoneSize,
  double textScale = 1.0,
  bool onboarding = false,
  String? initialLink,
  Future<void> Function(ClientFakeEnvironment env)? seed,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher
    ..localeTestValue = locale
    ..localesTestValue = [locale]
    ..textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });

  // A link that started the app (the platform gives it as the first route).
  if (initialLink != null) {
    tester.platformDispatcher.defaultRouteNameTestValue = initialLink;
  }

  mockCameraPlugin(tester);
  mockPathProviderPlugin(tester);
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  if (sl.isRegistered<BeforeFirstJoinGate>() &&
      sl<BeforeFirstJoinGate>() is ForwardingBeforeFirstJoinGate) {
    await sl.unregister<BeforeFirstJoinGate>();
  }
  registerApp(sl);
  if (!onboarding) await sl<GuestChoicesStore>().finish(null);
  if (seed != null) await seed(env);

  await tester.pumpWidget(app);
  await settleApp(tester);
  // Unmount the app before the environment goes (blocs, timers, streams).
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    // The dying screens are laid out once more with no room (a RenderFlex
    // of a leaving page reports an overflow): what a screen does while it
    // is shown is asserted by the test, not by the unmount.
    tester.takeException();
  });
  return ClientAppHandle._(tester, env);
}
