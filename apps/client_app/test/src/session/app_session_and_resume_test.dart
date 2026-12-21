import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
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
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Future<ClientAppLocalizations> _l10n([
  Locale locale = const Locale('en'),
]) => ClientAppLocalizations.delegate.load(locale);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<ClientNotificationsLocalizations> _notificationsL10n([
  Locale locale = const Locale('en'),
]) => ClientNotificationsLocalizations.delegate.load(locale);

Future<ClientProfileLocalizations> _profileL10n([
  Locale locale = const Locale('en'),
]) => ClientProfileLocalizations.delegate.load(locale);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(
    () => sl<PendingIntentRepository>().peek(),
  );
  return either?.fold((_) => null, (intent) => intent);
}

Future<void> _savePending(WidgetTester tester, PendingIntent intent) async {
  await tester.runAsync(() => sl<PendingIntentRepository>().save(intent));
}

late ClientProfileLocalizations _profile;

void main() {
  setUpAll(
    () async => _profile = await ClientProfileLocalizations.delegate.load(
      const Locale('en'),
    ),
  );

  group('resume after sign-in: a wall asks, the user returns to the tab', () {
    for (final tab in [
      (ClientMainTab.notifications, 'NotificationsTabRoute'),
      (ClientMainTab.profile, 'ProfileTabRoute'),
    ]) {
      testWidgets('the ${tab.$1.name} wall: the tab opens, once, with no '
          'prompt', (tester) async {
        final l10n = await _l10n();
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        await tapMainTab(
          tester,
          switch (tab.$1) {
            ClientMainTab.notifications => l10n.mainNavigationNotifications,
            _ => l10n.mainNavigationProfile,
          },
        );
        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallSignIn),
        );
        expect(await _pending(tester), PendingDestination.tab(tab.$1));

        await signInThroughTheApp(tester);

        expect(app.shows(tab.$2), isTrue);
        expect(
          find.text((await _sharedL10n()).registrationWallRegister),
          findsNothing,
        );
        expect(await _pending(tester), isNull, reason: 'taken: resumes once');
      });
    }

    testWidgets('an account that is not active resumes nothing', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );

      await signInThroughTheApp(tester, account: const ClientViewer.banned());

      expect(app.shows('AccountRestrictedRoute'), isTrue);
      expect(app.shows('NotificationsTabRoute'), isFalse);
      expect(await _pending(tester), isNull);
    });
  });

  group('sign-out', () {
    testWidgets('lands on guest Home, clears the tokens and the pending '
        'intent', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      await _savePending(
        tester,
        const PendingDestination.tab(ClientMainTab.profile),
      );

      await signOutThroughTheApp(tester);

      expect(app.shows('HomeTabRoute'), isTrue);
      expect(await _pending(tester), isNull);
      expect(
        await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
        isFalse,
      );
      // A guest again: the protected tabs are walls.
      await tapMainTab(tester, l10n.mainNavigationProfile);
      expect(
        find.text((await _profileL10n()).profileWallTitle),
        findsOneWidget,
      );
    });
  });

  group('the session ends', () {
    testWidgets('expired: one "Sign in" dialog over the same screen, however '
        'many requests fail', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);

      await endSessionThroughTheApp(tester, requests: 3);

      expect(find.text(_profile.sessionExpiredTitle), findsOneWidget);
      expect(alertAction(_profile.sessionExpiredSignIn), findsOneWidget);
      expect(alertAction(_profile.sessionExpiredNotNow), findsOneWidget);
      // The screen stays mounted under the dialog.
      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(
        find.text((await _notificationsL10n()).notificationsWallTitle),
        findsNothing,
      );
    });

    testWidgets('"Not now" returns to the guest shell', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await endSessionThroughTheApp(tester);

      await tapAlertAction(tester, _profile.sessionExpiredNotNow);
      await settleApp(tester, seconds: 3);

      expect(find.text(_profile.sessionExpiredTitle), findsNothing);
      expect(app.shows('HomeTabRoute'), isTrue);
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      expect(
        find.text((await _notificationsL10n()).notificationsWallTitle),
        findsOneWidget,
      );
    });

    testWidgets('"Sign in" with the same account closes onto the same screen '
        'and resumes nothing', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, _profile.sessionExpiredSignIn);
      await settleApp(tester);
      expect(app.shows(AuthWrapperRoute.name), isTrue);

      await signInThroughTheApp(tester);

      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(app.shows(AuthWrapperRoute.name), isFalse);
    });

    testWidgets('"Sign in" as another account rebuilds on Home and drops '
        'the pending intent', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await _savePending(
        tester,
        const PendingDestination.tab(ClientMainTab.profile),
      );
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, _profile.sessionExpiredSignIn);
      await settleApp(tester);

      await signInThroughTheApp(
        tester,
        account: const ClientViewer.signedIn(userId: 'user-2'),
      );

      expect(app.shows('HomeTabRoute'), isTrue);
      expect(await _pending(tester), isNull);
    });

    testWidgets('revoked: "You were signed out" with OK, then the guest '
        'shell', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);

      await endSessionThroughTheApp(tester, errorCode: 'SESSION_REVOKED');

      expect(find.text(_profile.sessionRevokedTitle), findsOneWidget);
      expect(alertAction(_profile.sessionExpiredSignIn), findsNothing);
      await tapAlertAction(tester, _profile.sessionRevokedOk);
      await settleApp(tester, seconds: 3);
      expect(find.text(_profile.sessionRevokedTitle), findsNothing);
      expect(app.shows('HomeTabRoute'), isTrue);
    });

    for (final locale in const [Locale('ru'), Locale('kk')]) {
      testWidgets('the expired dialog speaks ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = await _profileL10n(locale);
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
        );

        await endSessionThroughTheApp(tester);

        expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);
        expect(alertAction(l10n.sessionExpiredSignIn), findsOneWidget);
      });
    }

    testWidgets('a guest has no session to end: no dialog', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await endSessionThroughTheApp(tester);

      expect(find.text(_profile.sessionExpiredTitle), findsNothing);
      expect(app.shows('HomeTabRoute'), isTrue);
    });
  });
}
