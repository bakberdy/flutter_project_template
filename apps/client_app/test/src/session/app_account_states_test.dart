import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/shell/client_main_navigation_bar.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

final DateTime _until = DateTime.now().add(const Duration(days: 20));

Future<ClientProfileLocalizations> _l10n(Locale locale) =>
    ClientProfileLocalizations.delegate.load(locale);

Future<ClientAppLocalizations> _appL10n(Locale locale) =>
    ClientAppLocalizations.delegate.load(locale);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

/// The full-screen state replaced the whole app: no shell, no bar, no tab.
void _expectNoShell(ClientAppHandle app) {
  expect(find.byType(ClientMainNavigationBar), findsNothing);
  expect(app.shows('MainNavigationRoute'), isFalse);
  for (final route in ['FeedTabRoute', 'MyEventsTabRoute', 'ProfileTabRoute']) {
    expect(app.shows(route), isFalse, reason: route);
  }
}

void main() {
  group('suspended (BRQ-01 A19; spec 101-6)', () {
    for (final locale in _locales) {
      testWidgets('reason, end date, Appeal and Sign out replace the app in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
          viewer: ClientViewer.suspended(
            reason: 'Spam in chats',
            blockedUntil: _until,
            appealCaseId: 'case-7',
          ),
        );

        expect(app.routeChain, [
          'RootNavigationRoute',
          'AccountRestrictedRoute',
        ]);
        _expectNoShell(app);
        expect(find.text(l10n.accountRestrictedSuspendedTitle), findsOneWidget);
        expect(find.text('Spam in chats'), findsOneWidget);
        expect(
          find.text(l10n.accountRestrictedUntil(_until.toLocal())),
          findsOneWidget,
          reason: 'the end date of a suspension',
        );
        expect(find.text(l10n.accountRestrictedAppeal), findsOneWidget);
        expect(find.text(l10n.accountRestrictedSignOut), findsOneWidget);
        expect(find.text(l10n.accountRestrictedBannedTitle), findsNothing);
      });
    }

    testWidgets('without a known reason: the generic reason and no date', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.suspended(appealCaseId: 'case-7'),
      );

      expect(find.text(l10n.accountRestrictedSuspendedTitle), findsOneWidget);
      expect(find.text(l10n.accountRestrictedGenericReason), findsOneWidget);
      expect(find.textContaining(_until.year.toString()), findsNothing);
    });

    testWidgets('without a case to appeal there is no Appeal, only Sign out', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: ClientViewer.suspended(reason: 'Spam', blockedUntil: _until),
      );

      expect(find.text(l10n.accountRestrictedAppeal), findsNothing);
      expect(find.text(l10n.accountRestrictedSignOut), findsOneWidget);
    });

    testWidgets('a suspension that ended shows no old date or reason', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      final ended = DateTime.now().subtract(const Duration(days: 1));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: ClientViewer.suspended(reason: 'Spam', blockedUntil: ended),
      );

      expect(find.text('Spam'), findsNothing);
      expect(
        find.text(l10n.accountRestrictedUntil(ended.toLocal())),
        findsNothing,
      );
      expect(find.text(l10n.accountRestrictedGenericReason), findsOneWidget);
    });
  });

  group('banned (BRQ-01 A19)', () {
    for (final locale in _locales) {
      testWidgets('reason and Appeal, no end date, in ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = await _l10n(locale);
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
          viewer: const ClientViewer.banned(
            reason: 'Fraud',
            appealCaseId: 'case-9',
          ),
        );

        _expectNoShell(app);
        expect(find.text(l10n.accountRestrictedBannedTitle), findsOneWidget);
        expect(find.text('Fraud'), findsOneWidget);
        expect(find.text(l10n.accountRestrictedAppeal), findsOneWidget);
        expect(find.text(l10n.accountRestrictedSignOut), findsOneWidget);
        expect(find.text(l10n.accountRestrictedSuspendedTitle), findsNothing);
      });
    }

    testWidgets('reason unknown, no case: the generic reason and Sign out '
        'only', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.banned(),
      );

      expect(find.text(l10n.accountRestrictedGenericReason), findsOneWidget);
      expect(find.text(l10n.accountRestrictedAppeal), findsNothing);
      expect(find.text(l10n.accountRestrictedSignOut), findsOneWidget);
    });
  });

  group('what stays reachable from a restricted account', () {
    testWidgets('Appeal opens the appeal of its case, Back returns to the '
        'state', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.suspended(
          reason: 'Spam',
          appealCaseId: 'case-7',
        ),
      );

      await tapAlertFreeButton(tester, l10n.accountRestrictedAppeal);

      expect(app.shows(AppealFormRoute.name), isTrue);
      await tester.binding.handlePopRoute();
      await settleApp(tester);
      expect(app.routeChain, ['RootNavigationRoute', 'AccountRestrictedRoute']);
    });

    testWidgets('Sign out returns to the guest shell and clears the tokens', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.banned(reason: 'Fraud'),
      );

      await tapAlertFreeButton(tester, l10n.accountRestrictedSignOut);

      expect(app.shows('FeedTabRoute'), isTrue);
      expect(
        await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
        isFalse,
      );
    });

    testWidgets('Check again with the restriction lifted opens the shell', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.suspended(reason: 'Spam'),
      );
      await app.environment.setViewer(const ClientViewer.signedIn());

      await tapAlertFreeButton(tester, l10n.accountRestrictedCheckAgain);

      expect(app.shows('MainNavigationRoute'), isTrue);
      expect(app.shows('AccountRestrictedRoute'), isFalse);
    });

    testWidgets('Back and the system back do not leave the state', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.banned(reason: 'Fraud'),
      );

      await tester.binding.handlePopRoute();
      await settleApp(tester);

      expect(app.routeChain, ['RootNavigationRoute', 'AccountRestrictedRoute']);
    });

    testWidgets('a restricted account that signs in through the app lands on '
        'the state, not on the shell', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final appL10n = await _appL10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, appL10n.mainNavigationProfile);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );

      await signInThroughTheApp(
        tester,
        account: const ClientViewer.banned(reason: 'Fraud'),
      );

      expect(app.shows('AccountRestrictedRoute'), isTrue);
      expect(find.text(l10n.accountRestrictedBannedTitle), findsOneWidget);
    });
  });

  group('deletion pending and deleted (BRQ-01 A19)', () {
    for (final locale in _locales) {
      testWidgets('pending: the state with Sign out in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
          viewer: ClientViewer.deletionPending(dueOn: DateTime(2026, 12, 24)),
        );

        expect(app.routeChain, ['RootNavigationRoute', 'AccountDeletionRoute']);
        _expectNoShell(app);
        expect(find.text(l10n.userDeletionRequestedTitle), findsOneWidget);
        expect(find.text(l10n.userDeletionRequestedMessage), findsOneWidget);
        expect(find.text(l10n.userDeletionSignOut), findsOneWidget);
        expect(find.text(l10n.userDeletedTitle), findsNothing);
      });

      testWidgets('deleted: the state without a date in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
          viewer: const ClientViewer.deleted(),
        );

        _expectNoShell(app);
        expect(find.text(l10n.userDeletedTitle), findsOneWidget);
        expect(find.text(l10n.userDeletedMessage), findsOneWidget);
        expect(find.text(l10n.userDeletionSignOut), findsOneWidget);
        expect(find.text(l10n.userDeletionRequestedTitle), findsNothing);
      });
    }

    // BRQ-01 A19: "pending deletion -> full-screen state with the deletion
    // date". `GET /v1/users/me` (`UserAccountResponse`) carries only the
    // status, so a user who is already signed in with a pending deletion has
    // no date to show: it exists only for a refused sign-in
    // (`ACCOUNT_DELETION_PENDING`) and in the answer of the delete flow.
    testWidgets(
      'SKIPPED needs a backend contract change (deletion_due_on in '
      'UserAccountResponse): pending deletion of a signed-in user shows the '
      'date',
      (tester) async {
        final l10n = await _l10n(const Locale('en'));
        final due = DateTime(2026, 12, 24);
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: ClientViewer.deletionPending(dueOn: due),
        );

        expect(find.text(l10n.userDeletionRequestedDueOn(due)), findsOneWidget);
      },
      skip: true,
    );

    testWidgets('Sign out returns to the guest shell', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: ClientViewer.deletionPending(dueOn: DateTime(2026, 12, 24)),
      );

      await tapAlertFreeButton(tester, l10n.userDeletionSignOut);

      expect(app.shows('FeedTabRoute'), isTrue);
    });

    testWidgets('a refused sign-in shows the date over the guest Feed; "Back '
        'to the app" returns to it', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await app.open('/deletion-notice?dueOn=2026-12-24');

      expect(app.shows('DeletionNoticeRoute'), isTrue);
      expect(
        find.text(l10n.userDeletionRequestedDueOn(DateTime(2026, 12, 24))),
        findsOneWidget,
      );
      expect(find.text(l10n.userDeletionBackToApp), findsOneWidget);
      expect(find.text(l10n.userDeletionSignOut), findsNothing);

      await tapAlertFreeButton(tester, l10n.userDeletionBackToApp);
      expect(app.shows('FeedTabRoute'), isTrue);
    });
  });

  group('the account state wins over a pushed page', () {
    testWidgets('a suspended user who opens an event link keeps the state', (
      tester,
    ) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.suspended(reason: 'Spam'),
      );

      await app.open('/event/e-1');

      expect(app.routeChain, ['RootNavigationRoute', 'AccountRestrictedRoute']);
      expect(app.rootStack, ['RootNavigationRoute']);
    });
  });
}

/// Taps the button [label] of a full-screen state, clear of the debug dock.
Future<void> tapAlertFreeButton(WidgetTester tester, String label) =>
    tapClearOfDock(tester, find.widgetWithText(DsButton, label));
