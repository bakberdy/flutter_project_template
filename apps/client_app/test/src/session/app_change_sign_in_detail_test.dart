// The password and the e-mail address are changed on the provider's page in
// the browser: from the row of the Profile tab to what the app shows after it.
import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_auth/client_auth.dart';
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

import '../../support/register_app_objects.dart';

FakeBrowserAuthorizationDataSource get _browser =>
    sl<FakeBrowserAuthorizationDataSource>();

/// Opens the page of [row] from the Profile tab.
Future<ClientAppHandle> _openFromProfile(
  WidgetTester tester,
  String row,
) async {
  final l10n = await ClientAppLocalizations.delegate.load(const Locale('en'));
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerAppObjects,
    viewer: const ClientViewer.signedIn(),
  );
  await tapMainTab(tester, l10n.mainNavigationProfile);
  await tapVisible(tester, find.text(row));
  await settleApp(tester);
  return app;
}

Future<void> _continueInBrowser(WidgetTester tester) async {
  await tapVisible(
    tester,
    find.widgetWithText(DsButton, 'Continue in browser'),
  );
  await settleApp(tester, seconds: 1);
}

void _leaveTheApp(WidgetTester tester) => const [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
].forEach(tester.binding.handleAppLifecycleStateChanged);

void _comeBack(WidgetTester tester) => const [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
].forEach(tester.binding.handleAppLifecycleStateChanged);

Future<(String?, String?)> _tokens(WidgetTester tester) async {
  final tokens = await tester.runAsync(() async {
    final storage = sl<TokenStorage>();
    return (await storage.getAccessToken(), await storage.getRefreshToken());
  });
  return tokens ?? (null, null);
}

void main() {
  testWidgets('a changed password leads back to the profile, with the session '
      'of the browser', (tester) async {
    final app = await _openFromProfile(tester, 'Change password');
    expect(app.routeChain.last, ChangePasswordRoute.name);

    await _continueInBrowser(tester);

    expect(_browser.openedPages, [SignInDetail.password]);
    expect(app.routeChain.last, UserProfileRoute.name);
    expect(find.text('Password changed'), findsOneWidget);
    expect(await _tokens(tester), ('browser-access', 'browser-refresh'));
  });

  testWidgets('another account in the browser does not take over the app', (
    tester,
  ) async {
    final l10n = await ClientAuthLocalizations.delegate.load(
      const Locale('en'),
    );
    final app = await _openFromProfile(tester, 'Change password');
    _browser.session = const AccountSessionModel(
      accessToken: 'other-access',
      refreshToken: 'other-refresh',
      userId: 'user-2',
    );

    await _continueInBrowser(tester);

    expect(app.routeChain.last, ChangePasswordRoute.name);
    expect(find.text(l10n.authChangeAnotherAccount), findsOneWidget);
    expect(find.text(SampleAccountState.emailAddress), findsOneWidget);
    expect(await _tokens(tester), ('fake-access-token', 'fake-refresh-token'));
    expect(_browser.endedSessions, ['other-refresh']);
  });

  testWidgets('a new address shows when the person comes back from its '
      'link', (tester) async {
    final app = await _openFromProfile(tester, 'Change e-mail address');
    expect(find.text(SampleAccountState.emailAddress), findsOneWidget);
    // The page in the browser has no way back, so the person closes it.
    _browser.cancelNext();
    await _continueInBrowser(tester);
    expect(app.routeChain.last, ChangeEmailRoute.name);
    expect(find.text(SampleAccountState.emailAddress), findsOneWidget);

    // They open the link in another app and come back.
    _leaveTheApp(tester);
    sl<SampleAccountState>().email = 'new@example.com';
    _comeBack(tester);
    await settleApp(tester);

    expect(find.text('new@example.com'), findsOneWidget);
    expect(await _tokens(tester), ('fake-access-token', 'fake-refresh-token'));
  });

  testWidgets('a session that ended with the change goes on where it was after '
      'the next sign-in', (tester) async {
    final app = await _openFromProfile(tester, 'Change e-mail address');
    final profile = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    );
    // "Sign out from other devices" was ticked on the page.
    await endSessionThroughTheApp(tester);
    await tapAlertAction(tester, profile.sessionExpiredSignIn);
    await settleApp(tester);

    // The browser covers the app and leaves again before the tokens are here.
    _leaveTheApp(tester);
    _comeBack(tester);
    await settleApp(tester);
    await signInThroughTheApp(tester);

    expect(app.routeChain.last, ChangeEmailRoute.name);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);
  });

  testWidgets('a changed password does not close the prompt of a session that '
      'ended meanwhile', (tester) async {
    final app = await _openFromProfile(tester, 'Change password');
    final profile = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    );
    final page = _browser.hold = Completer<void>();
    await _continueInBrowser(tester);
    await endSessionThroughTheApp(tester);
    expect(find.text(profile.sessionExpiredTitle), findsOneWidget);

    page.complete();
    await settleApp(tester);

    expect(find.text('Password changed'), findsOneWidget);
    expect(find.text(profile.sessionExpiredTitle), findsOneWidget);
    expect(app.routeChain.last, ChangePasswordRoute.name);
    // An ended session is not brought back behind the prompt.
    expect(await _tokens(tester), (null, null));
  });
}
