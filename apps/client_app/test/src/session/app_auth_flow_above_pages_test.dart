import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The sign-in flow and the registration open above the root, never under a
/// page: a guest who asks for an account page sees the flow at once, backing
/// out returns to the app with nothing sent, and completing the sign-in
/// resumes the pending destination once. When the session ends over a page
/// above the root, the flow opens above that page and closes onto it.
const _en = Locale('en');

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(_en);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(
    () => sl<PendingIntentRepository>().peek(),
  );
  return either?.fold((_) => null, (intent) => intent);
}

/// The first screen of the sign-in flow, on screen.
Finder get _signInFlow => find.byType(DsPhoneField);

int _routeCount(ClientAppHandle app, String name) =>
    app.rootStack.where((route) => route == name).length;

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleApp(tester);
}

void _expectFlowAbove(ClientAppHandle app, String routeBelow) {
  expect(
    app.rootStack.last,
    AuthWrapperRoute.name,
    reason: 'the flow is the top of the root stack',
  );
  expect(_signInFlow, findsOneWidget, reason: 'the guest sees the flow');
  expect(app.rootStack, contains(routeBelow), reason: 'the app is underneath');
}

void _expectBackOn(ClientAppHandle app, String route) {
  expect(app.rootStack.last, route, reason: 'back returns to the app');
  expect(app.shows(AuthWrapperRoute.name), isFalse);
  expect(_signInFlow, findsNothing);
  expect(_routeCount(app, route), 1);
}

late ClientProfileLocalizations _profile;

void main() {
  setUpAll(
    () async => _profile = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    ),
  );

  group('a guest asks for an account page', () {
    Future<ClientAppHandle> openAccountPage(WidgetTester tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await app.open(ClientNotificationsPaths.settings);
      return app;
    }

    testWidgets('the flow shows on top of the app, the page is never built '
        'and the destination is stored', (tester) async {
      final app = await openAccountPage(tester);

      _expectFlowAbove(app, RootNavigationRoute.name);
      expect(app.rootStack, isNot(contains(NotificationSettingsRoute.name)));
      expect(
        await _pending(tester),
        const PendingDestination.tab(ClientMainTab.profile),
      );
    });

    testWidgets('backing out returns to the app and sends nothing', (
      tester,
    ) async {
      final app = await openAccountPage(tester);
      final sent = <String>[];
      FakeCallControl.instance.onCall = sent.add;

      await _back(tester);

      _expectBackOn(app, RootNavigationRoute.name);
      expect(sent.where((op) => op.startsWith('auth.')), isEmpty);
      // The request is over: asking again shows the flow again.
      await app.open(ClientNotificationsPaths.settings);
      _expectFlowAbove(app, RootNavigationRoute.name);
    });

    testWidgets('signing in resumes the destination once', (tester) async {
      final l10n = await _l10n();
      final app = await openAccountPage(tester);

      await signInThroughTheApp(tester);

      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(app.shows('ProfileTabRoute'), isTrue);
      expect(mainTabItem(l10n.mainNavigationProfile), findsOneWidget);
      expect(await _pending(tester), isNull, reason: 'taken: once');
    });

    testWidgets('a number with no account opens the registration above the '
        'app, and backing out returns to it', (tester) async {
      final app = await openAccountPage(tester);

      await signInWithoutAccountThroughTheApp(tester);

      expect(app.rootStack.last, RegistrationRoute.name);
      expect(app.rootStack, contains(RootNavigationRoute.name));
      expect(app.rootStack, isNot(contains(AuthWrapperRoute.name)));
      expect(_signInFlow, findsNothing);

      await _back(tester);
      // The registration steps pop first; leave the flow entirely.
      while (app.shows(RegistrationRoute.name)) {
        final before = app.routeChain.length;
        await _back(tester);
        if (app.routeChain.length == before &&
            app.shows(RegistrationRoute.name)) {
          break;
        }
      }

      _expectBackOn(app, RootNavigationRoute.name);
    });
  });

  group('the session expires over a page above the root', () {
    Future<(ClientAppHandle, ClientAppLocalizations)> openPage(
      WidgetTester tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await app.open(ClientNotificationsPaths.settings);
      expect(app.shows(NotificationSettingsRoute.name), isTrue);
      return (app, l10n);
    }

    testWidgets('"Sign in" shows the flow on top of the page; signing in '
        'closes it onto the same page', (tester) async {
      final (app, l10n) = await openPage(tester);
      final page = app.rootStack.last;
      await endSessionThroughTheApp(tester);
      expect(find.text(_profile.sessionExpiredTitle), findsOneWidget);

      await tapAlertAction(tester, _profile.sessionExpiredSignIn);
      await settleApp(tester);

      _expectFlowAbove(app, page);

      await signInThroughTheApp(tester);

      expect(app.rootStack.last, page, reason: 'the same page, still mounted');
      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(_routeCount(app, page), 1);
      expect(find.text(_profile.sessionExpiredTitle), findsNothing);
      expect(await _pending(tester), isNull, reason: 'resumes nothing');
    });

    testWidgets('"Not now" closes the page and lands on Home', (tester) async {
      final (app, l10n) = await openPage(tester);
      await endSessionThroughTheApp(tester);

      await tapAlertAction(tester, _profile.sessionExpiredNotNow);
      await settleApp(tester, seconds: 3);

      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('HomeTabRoute'), isTrue);
      expect(find.text(_profile.sessionExpiredTitle), findsNothing);
    });

    testWidgets('revoked: OK closes the page and lands on Home', (
      tester,
    ) async {
      final (app, l10n) = await openPage(tester);
      await endSessionThroughTheApp(tester, errorCode: 'SESSION_REVOKED');
      expect(find.text(_profile.sessionRevokedTitle), findsOneWidget);

      await tapAlertAction(tester, _profile.sessionRevokedOk);
      await settleApp(tester, seconds: 3);

      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('HomeTabRoute'), isTrue);
    });

    testWidgets('closing the flow without signing in ends in guest mode, '
        'with no dialog left and nothing sent', (tester) async {
      final (app, l10n) = await openPage(tester);
      final page = app.rootStack.last;
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, _profile.sessionExpiredSignIn);
      await settleApp(tester);
      _expectFlowAbove(app, page);
      final sent = <String>[];
      FakeCallControl.instance.onCall = sent.add;

      await _back(tester);

      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(_signInFlow, findsNothing);
      expect(find.text(_profile.sessionExpiredTitle), findsNothing);
      expect(
        app.rootStack,
        [RootNavigationRoute.name],
        reason: 'the page of the signed-out user is closed: Home',
      );
      expect(app.shows('HomeTabRoute'), isTrue);
      expect(sent.where((op) => op.startsWith('auth.')), isEmpty);
    });
  });
}
