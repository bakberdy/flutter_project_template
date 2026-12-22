import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';

const _profile = 'ProfilePage';

const _anotherAccount =
    'You signed in to another account in the browser, and the change was made '
    'there. This account stays as it was.';

void main() {
  usePackageAssets();

  late ClientFakeEnvironment environment;
  late FakeBrowserAuthorizationDataSource browser;

  setUp(() async {
    environment = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    browser = sl<FakeBrowserAuthorizationDataSource>();
  });
  tearDown(() => environment.dispose());

  /// Opens the page of [path] above another one, as the profile does.
  Future<ClientTestRouter> open(
    WidgetTester tester,
    String path, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    final shell = await pumpClientRoutes(
      tester,
      routes: [
        NamedRouteDef(
          name: _profile,
          path: '/profile',
          builder: (_, _) => const Scaffold(),
        ),
        ...clientAuthAccountRoutes,
      ],
      path: '/profile',
      locale: locale,
      textScale: textScale,
    );
    unawaited(shell.root.pushPath(path));
    await settleClient(tester);
    return shell;
  }

  Finder button() => find.widgetWithText(DsButton, 'Continue in browser');

  Future<void> press(WidgetTester tester) async {
    await tester.tap(button());
    await settleClient(tester);
  }

  int reloads(ClientTestRouter shell) =>
      shell.navigation.sent.whereType<RefreshUserCommand>().length;

  const password = ClientAuthPaths.changePassword;
  const email = ClientAuthPaths.changeEmail;

  for (final (path, title, detail) in [
    (password, 'Change password', SignInDetail.password),
    (email, 'Change e-mail address', SignInDetail.email),
  ]) {
    group('"$title"', () {
      testWidgets('names the account to sign in with, and has no field', (
        tester,
      ) async {
        final shell = await open(tester, path);

        expect(find.text(title), findsOneWidget);
        expect(find.text(SampleAccountState.emailAddress), findsOneWidget);
        // Neither a password nor an address is typed in the app.
        expect(find.byType(EditableText), findsNothing);
        expect(reloads(shell), 1);
      });

      testWidgets('opens the browser only when the button is pressed', (
        tester,
      ) async {
        await open(tester, path);
        expect(browser.openedPages, isEmpty);
        final page = browser.hold = Completer<void>();

        await tester.tap(button());
        await tester.pump();

        expect(browser.openedPages, [detail]);
        expect(tester.widget<DsButton>(button()).loading, isTrue);

        page.complete();
        await settleClient(tester);
      });

      testWidgets('stays as it was after a closed browser', (tester) async {
        final shell = await open(tester, path);
        browser.cancelNext();

        await press(tester);

        expect(find.byType(SnackBar), findsNothing);
        expect(find.text(title), findsOneWidget);
        expect(tester.widget<DsButton>(button()).onPressed, isNotNull);
        expect(shell.navigation.sent, everyElement(isA<RefreshUserCommand>()));
      });

      testWidgets('says that another account was changed', (tester) async {
        final shell = await open(tester, path);
        browser.session = const AccountSessionModel(
          accessToken: 'other-access',
          refreshToken: 'other-refresh',
          userId: 'user-2',
        );

        await press(tester);

        expect(find.text(_anotherAccount), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(shell.navigation.sent, everyElement(isA<RefreshUserCommand>()));
        expect(
          await tester.runAsync(sl<TokenStorage>().getRefreshToken),
          'fake-refresh-token',
        );
      });

      testWidgets('says that the change was not made', (tester) async {
        await open(tester, path);
        browser.outcome = SignInDetailOutcome.error;

        await press(tester);

        expect(
          find.text('The change was not made. Try again later.'),
          findsOneWidget,
        );
        expect(find.text(title), findsOneWidget);
      });

      for (final locale in clientTestLocales) {
        testWidgets('meets the accessibility guidelines at 200 % text in '
            '$locale', (tester) async {
          await open(tester, path, locale: locale, textScale: 2);

          expect(tester.takeException(), isNull);
          await expectAccessibilityGuidelines(tester);
        });
      }
    });
  }

  testWidgets('a changed password is said on the page below', (tester) async {
    final shell = await open(tester, password);

    await press(tester);

    expect(find.text('Password changed'), findsOneWidget);
    expect(shell.root.topRoute.name, _profile);
  });

  testWidgets('a page for the address that reports success changes nothing '
      'here: the address was the old one', (tester) async {
    final shell = await open(tester, email);

    await press(tester);

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Change e-mail address'), findsOneWidget);
    expect(reloads(shell), 2);
  });

  testWidgets('the new address shows once its link was opened', (
    tester,
  ) async {
    final shell = await open(tester, email);
    // "Confirmation email sent" has no way back: the person closes it.
    browser.cancelNext();
    await press(tester);
    expect(reloads(shell), 2);

    // The link is opened in the mail app, and the person comes back.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    sl<SampleAccountState>().email = 'new@example.com';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reloads(shell), 3);
    await shell.refreshViewer(tester);

    expect(find.text('new@example.com'), findsOneWidget);
    expect(find.text(SampleAccountState.emailAddress), findsNothing);
  });

  testWidgets('below another page, as the sign-in after an ended session, the '
      'address is not loaded again', (tester) async {
    final shell = await open(tester, email);
    unawaited(shell.root.pushPath('/profile'));
    await settleClient(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(reloads(shell), 1);
  });

  testWidgets('coming back to the app does not reload for the password', (
    tester,
  ) async {
    final shell = await open(tester, password);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(reloads(shell), 1);
  });
}
