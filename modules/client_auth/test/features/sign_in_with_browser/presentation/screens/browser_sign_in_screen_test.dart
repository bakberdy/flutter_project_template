import 'dart:async';

import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  late ClientFakeEnvironment environment;
  late FakeBrowserAuthorizationDataSource browser;

  setUp(() async {
    environment = await ClientFakeEnvironment.create(keycloak: true);
    browser = sl<FakeBrowserAuthorizationDataSource>();
  });
  tearDown(() => environment.dispose());

  Future<ClientTestRouter> pump(
    WidgetTester tester, {
    SignInMode mode = SignInMode.signIn,
    double textScale = 1,
  }) => pumpClientRoutes(
    tester,
    routes: clientAuthBrowserFlowRoutes,
    path: ClientAuthPaths.signInWith(mode: mode.name),
    textScale: textScale,
  );

  Finder button(String label) => find.widgetWithText(DsButton, label);

  DsButton widgetOf(WidgetTester tester, String label) =>
      tester.widget<DsButton>(button(label));

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await settleClient(tester);
  }

  testWidgets('offers to sign in or to create an account', (tester) async {
    await pump(tester);

    expect(find.text('Sign in or create an account'), findsOneWidget);
    expect(widgetOf(tester, 'Sign in').type, DsButtonType.primary);
    expect(widgetOf(tester, 'Create account').type, DsButtonType.outlined);
    // No password is typed in the app.
    expect(find.byType(EditableText), findsNothing);
  });

  testWidgets('a registration puts "Create account" first', (tester) async {
    await pump(tester, mode: SignInMode.register);

    expect(widgetOf(tester, 'Create account').type, DsButtonType.primary);
    expect(widgetOf(tester, 'Sign in').type, DsButtonType.outlined);
    expect(
      tester.getTopLeft(button('Create account')).dy,
      lessThan(tester.getTopLeft(button('Sign in')).dy),
    );
  });

  testWidgets('each button opens its page of the provider', (tester) async {
    final shell = await pump(tester);

    await press(tester, 'Create account');

    expect(browser.requests, [SignInMode.register]);
    expect(shell.navigation.sent, [isA<AuthenticatedCommand>()]);
  });

  testWidgets('while the browser is open neither button can be pressed', (
    tester,
  ) async {
    await pump(tester);
    browser.hold = Completer<void>();

    await tester.tap(button('Sign in'));
    await tester.pump();

    expect(widgetOf(tester, 'Sign in').loading, isTrue);
    expect(widgetOf(tester, 'Create account').onPressed, isNull);

    browser.hold?.complete();
    await settleClient(tester);
  });

  testWidgets('a closed browser leaves the screen as it was', (tester) async {
    final shell = await pump(tester);
    browser.cancelNext();

    await press(tester, 'Sign in');

    expect(find.byType(SnackBar), findsNothing);
    expect(widgetOf(tester, 'Sign in').onPressed, isNotNull);
    expect(widgetOf(tester, 'Create account').onPressed, isNotNull);
    expect(shell.navigation.sent, isEmpty);
  });

  testWidgets('a failure is said, and the person may try again', (
    tester,
  ) async {
    await pump(tester);
    browser.error = FlutterAppAuthPlatformException(
      code: 'no_browser_available',
      platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
    );

    await press(tester, 'Sign in');

    expect(
      find.text(
        'This device has no browser. Install or turn on a browser and try '
        'again.',
      ),
      findsOneWidget,
    );
    expect(widgetOf(tester, 'Sign in').onPressed, isNotNull);
  });

  testWidgets('meets the accessibility guidelines at 200 % text', (
    tester,
  ) async {
    await pump(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    await expectAccessibilityGuidelines(tester);
  });
}
