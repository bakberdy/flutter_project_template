import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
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

import '../../support/app_registration.dart';
import '../../support/route_stack.dart';

/// The sign-in behaviour of the real app, told only by what a person sees and
/// by the route stacks, so it holds however the app opens the flow.
const _en = Locale('en');
const _suspended = ClientViewer.suspended(reason: 'Spam');

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(_en);

Future<ClientProfileLocalizations> _profileL10n() =>
    ClientProfileLocalizations.delegate.load(_en);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<ClientNotificationsLocalizations> _notificationsL10n([
  Locale locale = const Locale('en'),
]) => ClientNotificationsLocalizations.delegate.load(locale);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(
    () => sl<PendingIntentRepository>().peek(),
  );
  return either?.fold((_) => null, (intent) => intent);
}

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is DsButton && widget.label == label,
  description: 'DsButton "$label"',
);

Future<Finder> _wallSignIn() async =>
    find.text((await _sharedL10n()).registrationWallSignIn);

bool _selected(WidgetTester tester, String tab) =>
    tester.widget<DsNavigationItem>(mainTabItem(tab)).selected;

/// Two taps with no frame in between: a double tap of a person.
Future<void> _tapTwice(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.tapAt(at);
  await settleApp(tester, seconds: 3);
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleApp(tester);
}

void _expectSignInShown(ClientAppHandle app) {
  expectRouteShown(app.router, AuthWrapperRoute.name);
  expect(find.byType(DsPhoneField), findsOneWidget);
}

void _expectNoFlow(ClientAppHandle app) {
  expectRouteGone(app.router, AuthWrapperRoute.name);
  expectRouteGone(app.router, RegistrationRoute.name);
  expect(
    find.byType(DsPhoneField, skipOffstage: false),
    findsNothing,
    reason: 'no sign-in screen is left, not even a covered one',
  );
}

void _expectRegistrationShown(ClientAppHandle app) {
  expectRouteShown(app.router, RegistrationRoute.name);
  expectRouteGone(app.router, AuthWrapperRoute.name);
}

/// Guest Home with no page, flow or dialog above it.
Future<void> _expectGuestHome(WidgetTester tester, ClientAppHandle app) async {
  final l10n = await _l10n();
  _expectNoFlow(app);
  expect(app.rootStack, [RootNavigationRoute.name]);
  expect(app.shows('HomeTabRoute'), isTrue);
  expect(find.text(_profile.sessionExpiredTitle), findsNothing);
  await tapMainTab(tester, l10n.mainNavigationProfile);
  expect(
    find.text((await _profileL10n()).profileWallTitle),
    findsOneWidget,
    reason: 'a guest',
  );
}

/// A signed-in viewer with the notification settings open above the root.
Future<ClientAppHandle> _openSettingsPage(
  WidgetTester tester, {
  ClientViewer viewer = const ClientViewer.signedIn(),
}) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    viewer: viewer,
  );
  await app.open(ClientNotificationsPaths.settings);
  expect(app.rootStack.last, NotificationSettingsRoute.name);
  return app;
}

/// The session of the signed-in viewer expired; "Sign in" is tapped.
Future<void> _expireAndAskToSignIn(WidgetTester tester) async {
  await endSessionThroughTheApp(tester);
  expect(find.text(_profile.sessionExpiredTitle), findsOneWidget);
  await tapAlertAction(tester, _profile.sessionExpiredSignIn);
  await settleApp(tester);
}

/// A guest on [tab] (its label) opens the flow from the wall of the tab.
Future<ClientAppHandle> _askFromTab(WidgetTester tester, String tab) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
  );
  await tapMainTab(tester, tab);
  await tapVisible(tester, await _wallSignIn());
  _expectSignInShown(app);
  return app;
}

late ClientProfileLocalizations _profile;

void main() {
  setUpAll(
    () async => _profile = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    ),
  );

  group('a suspended account whose session expired signs in again', () {
    Future<ClientAppHandle> pumpSuspended(WidgetTester tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: _suspended,
      );
      expect(app.routeChain.last, AccountRestrictedRoute.name);
      return app;
    }

    testWidgets('over the account state: the flow opens, and signing in '
        'returns to the state', (tester) async {
      final app = await pumpSuspended(tester);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInThroughTheApp(tester, account: _suspended);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.routeChain.last, AccountRestrictedRoute.name);
      expect(find.text('Spam'), findsNothing);
      expect(app.shows('MainNavigationRoute'), isFalse);
    });

    // The session end is checked before the account status: the guard
    // refuses `/sign-in` to a restricted account, except after its session
    // ended.
    testWidgets('over the legal documents: the flow opens on top, and signing '
        'in returns to them', (tester) async {
      final app = await pumpSuspended(tester);
      await app.open(ClientPreferencesPaths.legalDocuments);
      expect(app.rootStack.last, LegalDocumentsRoute.name);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInThroughTheApp(tester, account: _suspended);

      _expectNoFlow(app);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        LegalDocumentsRoute.name,
      ]);
    });

    testWidgets('a suspended account whose session is intact cannot open the '
        'sign-in by path', (tester) async {
      final app = await pumpSuspended(tester);

      await app.open(ClientAuthPaths.signInWith());

      _expectNoFlow(app);
      expect(app.routeChain.last, AccountRestrictedRoute.name);
    });
  });

  group('two quick taps open one flow', () {
    testWidgets('on the wall of a tab: Back leaves the one flow for the tab', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      final signIn = await _wallSignIn();
      await tester.ensureVisible(signIn);
      await tester.pump();

      await _tapTwice(tester, tester.getCenter(signIn));

      _expectSignInShown(app);

      await _back(tester);
      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('NotificationsTabRoute'), isTrue);
    });
  });

  group('the session expired and the number has no account', () {
    Future<void> expectLeavingEndsOnGuestHome(
      WidgetTester tester,
      ClientAppHandle app,
    ) async {
      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInWithoutAccountThroughTheApp(tester);
      _expectRegistrationShown(app);

      await _back(tester);
      await _expectGuestHome(tester, app);
    }

    testWidgets('from a tab: leaving the registration ends on guest Home', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);

      await expectLeavingEndsOnGuestHome(tester, app);
    });

    testWidgets('above a pushed page: leaving the registration ends on '
        'guest Home with no page above it', (tester) async {
      final app = await _openSettingsPage(tester);

      await expectLeavingEndsOnGuestHome(tester, app);
    });
  });

  group('a registration completed after an account page asked', () {
    testWidgets('the flow closes and the Profile tab opens, once', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await app.open(ClientNotificationsPaths.settings);
      _expectSignInShown(app);
      await signInWithoutAccountThroughTheApp(tester);
      _expectRegistrationShown(app);

      await fillRegistrationThroughTheApp(tester);
      await submitRegistrationThroughTheApp(tester);

      expect(
        sl<SampleRegistrationDataSource>().registrations,
        hasLength(1),
      );
      _expectNoFlow(app);
      expect(app.shows('ProfileTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationProfile), isTrue);
      expect(await _pending(tester), isNull, reason: 'taken: once');
    });
  });

  group('the registration from a tab', () {
    testWidgets('B4: it replaces the sign-in; Back returns to the same tab', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);

      await signInWithoutAccountThroughTheApp(tester);
      _expectRegistrationShown(app);
      expect(find.byType(DsPhoneField), findsNothing);

      await _back(tester);

      _expectNoFlow(app);
      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationNotifications), isTrue);
    });

    testWidgets('B5: a used registration token returns to the phone step', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);
      sl<SampleAccounts>().revokeTokens();

      await submitRegistrationThroughTheApp(tester);

      expect(sl<SampleRegistrationDataSource>().registrations, isEmpty);
      expectRouteGone(app.router, RegistrationRoute.name);
      _expectSignInShown(app);
    });

    testWidgets('B6: a completed registration lands on Home', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await app.open(ClientAuthPaths.signInWith());
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);

      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.shows('HomeTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationHome), isTrue);

      // Signing out later lands on guest Home without the flow.
      await signOutThroughTheApp(tester);
      await _expectGuestHome(tester, app);
    });

    testWidgets('B6: a pending tab wins over Home', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallRegister),
      );
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);

      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationNotifications), isTrue);
      expect(await _pending(tester), isNull);
    });
  });

  testWidgets('B7: the selected tab survives the session load after sign-in', (
    tester,
  ) async {
    final l10n = await _l10n();
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
    );
    await tapMainTab(tester, l10n.mainNavigationNotifications);
    // No intent: nothing but the kept shell selects the tab again.
    await app.open(ClientAuthPaths.signInWith());
    expect(await _pending(tester), isNull);

    await signInThroughTheApp(tester);

    _expectNoFlow(app);
    expect(app.shows('NotificationsTabRoute'), isTrue);
    expect(_selected(tester, l10n.mainNavigationNotifications), isTrue);
    expect(
      find.text((await _notificationsL10n()).notificationsWallTitle),
      findsNothing,
    );
  });

  testWidgets('B8: signing in after the session expired returns to the same '
      'page, still mounted', (tester) async {
    final notifications = await _notificationsL10n();
    final app = await _openSettingsPage(tester);
    final title = find.text(notifications.notificationSettingsTitle);
    expect(title, findsOneWidget);
    final written = tester.element(title);

    await _expireAndAskToSignIn(tester);
    _expectSignInShown(app);
    await signInThroughTheApp(tester);

    _expectNoFlow(app);
    expect(app.rootStack, [
      RootNavigationRoute.name,
      NotificationSettingsRoute.name,
    ]);
    expect(
      tester.element(find.text(notifications.notificationSettingsTitle)),
      same(written),
      reason: 'the same page stayed mounted',
    );
  });

  testWidgets('B13: a sign-in refused for a pending deletion shows its date; '
      '"Back to the app" returns to guest Home', (
    tester,
  ) async {
    final profile = await _profileL10n();
    final dueOn = DateTime.utc(2026, 12, 24, 12);
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
    );
    await app.open(ClientAuthPaths.signInWith());

    await signInThroughTheApp(
      tester,
      account: ClientViewer.deletionPending(dueOn: dueOn),
    );

    _expectNoFlow(app);
    expect(
      find.text(profile.userDeletionRequestedDueOn(dueOn)),
      findsOneWidget,
    );
    expect(find.text(profile.userDeletionSignOut), findsNothing);

    await tapClearOfDock(tester, _button(profile.userDeletionBackToApp));

    expect(find.text(profile.userDeletionRequestedDueOn(dueOn)), findsNothing);
    await _expectGuestHome(tester, app);
  });

  group('the session load fails after sign-in', () {
    testWidgets('above a page: the flow closes, the failure page shows and '
        'the destination stays stored', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await app.open(ClientNotificationsPaths.settings);
      _expectSignInShown(app);
      FakeCallControl.instance.failNextOffline(
        SampleUserProfileRemoteDataSource.getCurrentUserOp,
      );

      await signInThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(find.text(l10n.sessionLoadFailureTitle), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
      expect(
        await _pending(tester),
        const PendingDestination.tab(ClientMainTab.profile),
        reason: 'the destination stays for the next sign-in',
      );
    });

    testWidgets('from a tab: the flow closes and the failure page shows', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      FakeCallControl.instance.failNextOffline(
        SampleUserProfileRemoteDataSource.getCurrentUserOp,
      );

      await signInThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(find.text(l10n.sessionLoadFailureTitle), findsOneWidget);
    });
  });

  group('another account signs in after the session expired', () {
    testWidgets('over an open page: the page closes and the person lands on '
        'Home', (tester) async {
      final app = await _openSettingsPage(tester);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        NotificationSettingsRoute.name,
      ]);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);
      await signInThroughTheApp(
        tester,
        account: const ClientViewer.signedIn(userId: 'user-2'),
      );

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('HomeTabRoute'), isTrue);
      expect(find.byType(DsPhoneField, skipOffstage: false), findsNothing);
    });
  });

  group('the sign-in swapped for the registration during a re-sign-in', () {
    testWidgets('the flow counts as open and the stale user stays under it; '
        'completing the registration lands on Home', (tester) async {
      // Not the user the registration creates (`user-1`).
      final app = await _openSettingsPage(
        tester,
        viewer: const ClientViewer.signedIn(userId: 'old-user'),
      );
      await _expireAndAskToSignIn(tester);

      await signInWithoutAccountThroughTheApp(tester);

      _expectRegistrationShown(app);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        NotificationSettingsRoute.name,
        RegistrationRoute.name,
      ], reason: 'the stale user and its page stay under the registration');

      await fillRegistrationThroughTheApp(tester);
      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('HomeTabRoute'), isTrue);
    });
  });

  group('a later step opened by path', () {
    testWidgets('does nothing while the flow is open', (tester) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      final before = app.rootStack;

      await app.open('${ClientAuthPaths.signIn}/code');

      expect(app.rootStack, before);
      _expectSignInShown(app);
    });

    testWidgets('opens nothing for a guest', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await app.open('${ClientAuthPaths.signUp}/profile');

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
    });
  });
}
