import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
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

import '../../support/register_app_objects.dart';

/// The app of a build that names a provider (`OIDC_ISSUER`): signing in
/// happens on the provider's page in the browser.
const _en = Locale('en');

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(_en);

Future<ClientAuthLocalizations> _authL10n() =>
    ClientAuthLocalizations.delegate.load(_en);

Future<SharedLocalizations> _sharedL10n() =>
    SharedLocalizations.delegate.load(_en);

Future<ClientNotificationsLocalizations> _notificationsL10n() =>
    ClientNotificationsLocalizations.delegate.load(_en);

FakeBrowserAuthorizationDataSource get _browser =>
    sl<FakeBrowserAuthorizationDataSource>();

Future<ClientAppHandle> _pumpApp(
  WidgetTester tester, {
  ClientViewer viewer = ClientViewer.guest,
}) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerAppObjects,
  viewer: viewer,
  keycloak: true,
);

Future<void> _press(WidgetTester tester, String label) async {
  await tapVisible(tester, find.widgetWithText(DsButton, label));
  await settleApp(tester, seconds: 3);
}

/// The guest's Notifications tab asks to sign in.
Future<void> _openFromWall(WidgetTester tester) async {
  await tapMainTab(tester, (await _l10n()).mainNavigationNotifications);
  await tapVisible(
    tester,
    find.text((await _sharedL10n()).registrationWallSignIn),
  );
  await settleApp(tester);
}

void main() {
  testWidgets('a guest signs in on the page of the provider and returns to '
      'where they were', (tester) async {
    final app = await _pumpApp(tester);
    await _openFromWall(tester);

    expect(app.shows(BrowserSignInRoute.name), isTrue);
    expect(find.byType(DsPhoneField), findsNothing);

    await _press(tester, (await _authL10n()).authBrowserSignIn);

    expect(_browser.requests, [SignInMode.signIn]);
    expect(app.shows(AuthWrapperRoute.name), isFalse);
    expect(app.shows('NotificationsTabRoute'), isTrue);
    expect(
      find.text((await _notificationsL10n()).notificationsWallTitle),
      findsNothing,
    );
  });

  testWidgets('closing the browser leaves the sign-in screen, without an '
      'error', (tester) async {
    final app = await _pumpApp(tester);
    await _openFromWall(tester);
    _browser.cancelNext();

    await _press(tester, (await _authL10n()).authBrowserSignIn);

    expect(app.shows(BrowserSignInRoute.name), isTrue);
    expect(find.byType(DsSnackbar), findsNothing);
    expect(
      await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
      isFalse,
    );
  });

  testWidgets('asking to register opens the registration page of the '
      'provider', (tester) async {
    final app = await _pumpApp(tester);

    await app.open(
      ClientAuthPaths.signInWith(mode: SignInMode.register.name),
    );
    await _press(tester, (await _authL10n()).authBrowserRegister);

    expect(_browser.requests, [SignInMode.register]);
    expect(app.shows(AuthWrapperRoute.name), isFalse);
  });

  testWidgets('signing out leaves a guest who can sign in again', (
    tester,
  ) async {
    final app = await _pumpApp(tester);
    await _openFromWall(tester);
    await _press(tester, (await _authL10n()).authBrowserSignIn);

    await signOutThroughTheApp(tester);

    expect(app.shows('HomeTabRoute'), isTrue);
    expect(
      await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
      isFalse,
    );
    await _openFromWall(tester);
    expect(app.shows(BrowserSignInRoute.name), isTrue);
  });

  testWidgets('a session ended by the provider offers to sign in again', (
    tester,
  ) async {
    final profile = await ClientProfileLocalizations.delegate.load(_en);
    final app = await _pumpApp(tester, viewer: const ClientViewer.signedIn());
    await tapMainTab(tester, (await _l10n()).mainNavigationNotifications);

    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, profile.sessionExpiredSignIn);
    await settleApp(tester);

    expect(app.shows(BrowserSignInRoute.name), isTrue);
  });

  testWidgets('the app has no registration or phone verification pages of its '
      'own', (tester) async {
    final app = await _pumpApp(tester);

    expect(app.router.matcher.match(ClientAuthPaths.signUp), isNull);
    expect(
      app.router.matcher.match(ClientAuthPaths.phoneVerification),
      isNull,
    );
  });
}
