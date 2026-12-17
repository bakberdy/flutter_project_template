import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_config.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// No overflow or other Flutter exception in the shell, each tab wall, the
/// full-screen states and the overlays at the narrow phone (320 pt) and at
/// 200 % text, in en, ru and kk (`testClientLayouts` fails on any).

const _longReason =
    'Repeated messages to other people that were reported by several '
    'participants of the meetups you attended in the last month';

Future<ClientAppHandle> _pump(
  WidgetTester tester,
  ClientLayout layout, {
  ClientViewer viewer = ClientViewer.guest,
  AppConfigResponse? config,
}) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerSessionObjects,
  viewer: viewer,
  locale: layout.locale,
  size: layout.size,
  textScale: layout.textScale,
  seed: (_) async {
    if (config != null) setAppConfig(config);
  },
);

Future<ClientAppLocalizations> _l10n(ClientLayout layout) =>
    ClientAppLocalizations.delegate.load(layout.locale);

Future<ClientAuthLocalizations> _authL10n(ClientLayout layout) =>
    ClientAuthLocalizations.delegate.load(layout.locale);

Future<SharedLocalizations> _sharedL10n(ClientLayout layout) =>
    SharedLocalizations.delegate.load(layout.locale);

void main() {
  testClientLayouts('the guest shell: Feed and the bar', (
    tester,
    layout,
  ) async {
    final app = await _pump(tester, layout);

    expect(app.shows('FeedTabRoute'), isTrue);
  });

  for (final tab in ['myEvents', 'notifications', 'profile']) {
    testClientLayouts('the guest wall of $tab', (tester, layout) async {
      final l10n = await _l10n(layout);
      await _pump(tester, layout);

      await tapMainTab(
        tester,
        switch (tab) {
          'myEvents' => l10n.mainNavigationMyEvents,
          'notifications' => l10n.mainNavigationNotifications,
          _ => l10n.mainNavigationProfile,
        },
      );

      expect(
        find.text((await _sharedL10n(layout)).registrationWallRegister),
        findsOneWidget,
      );
    });
  }

  for (final tab in ['myEvents', 'notifications', 'profile']) {
    testClientLayouts('the signed-in tab $tab', (tester, layout) async {
      final l10n = await _l10n(layout);
      final long = 'A very long notification title that goes on ' * 3;
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        seed: (_) async {
          sl<FakeNotificationRemoteDataSource>()
            ..add(id: 'n-1', title: long, message: long)
            ..add(id: 'n-2');
        },
      );

      await tapMainTab(
        tester,
        switch (tab) {
          'myEvents' => l10n.mainNavigationMyEvents,
          'notifications' => l10n.mainNavigationNotifications,
          _ => l10n.mainNavigationProfile,
        },
      );
    });
  }

  testClientLayouts('the walls of a profile and of a request', (
    tester,
    layout,
  ) async {
    final app = await _pump(tester, layout);

    await app.open('/user-profile/u-2');
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    await app.open('/request/r-1');

    expect(app.shows('RequestWallRoute'), isTrue);
  });

  testClientLayouts('the sign-in over the shell', (tester, layout) async {
    final app = await _pump(tester, layout);

    await app.open('/sign-in');

    expect(app.shows('AuthWrapperRoute'), isTrue);
  });

  for (final viewer in [
    ClientViewer.suspended(
      reason: _longReason,
      blockedUntil: DateTime.now().add(const Duration(days: 20)),
      appealCaseId: 'case-1',
    ),
    const ClientViewer.banned(reason: _longReason, appealCaseId: 'case-2'),
    ClientViewer.deletionPending(dueOn: DateTime(2026, 12, 24)),
    const ClientViewer.deleted(),
  ]) {
    testClientLayouts('the full-screen state of ${viewer.label}', (
      tester,
      layout,
    ) async {
      final app = await _pump(tester, layout, viewer: viewer);

      expect(app.shows('MainNavigationRoute'), isFalse);
    });
  }

  testClientLayouts('the deletion notice over the guest Feed', (
    tester,
    layout,
  ) async {
    final app = await _pump(tester, layout);

    await app.open('/deletion-notice?dueOn=2026-12-24');

    expect(app.shows('DeletionNoticeRoute'), isTrue);
  });

  testClientLayouts('the optional update banner and the maintenance banner '
      'together', (tester, layout) async {
    final start = DateTime.now().toUtc().add(const Duration(hours: 3));
    await _pump(
      tester,
      layout,
      config: appConfig(
        update: 'optional',
        maintenance: maintenanceWindow(
          startsAt: start,
          endsAt: start.add(const Duration(hours: 2)),
        ),
      ),
    );
  });

  testClientLayouts('the mandatory update state', (tester, layout) async {
    await _pump(tester, layout, config: appConfig(update: 'mandatory'));
  });

  testClientLayouts('the mandatory update state with a store that fails', (
    tester,
    layout,
  ) async {
    final l10n = await _authL10n(layout);
    await _pump(tester, layout, config: appConfig(update: 'mandatory'));
    sl<FakeStoreOpener>().reachable = false;

    await tapVisible(
      tester,
      find.widgetWithText(DsButton, l10n.appUpdateAction),
    );

    expect(find.text(l10n.appUpdateStoreFailedDescription), findsOneWidget);
  });

  testClientLayouts('maintenance in progress', (tester, layout) async {
    final start = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    await _pump(
      tester,
      layout,
      config: appConfig(
        maintenance: maintenanceWindow(
          startsAt: start,
          endsAt: start.add(const Duration(hours: 2)),
        ),
      ),
    );
    await answerServiceUnavailableThroughTheApp(tester);
  });

  testClientLayouts('the session-expired dialog and the signed-out popup', (
    tester,
    layout,
  ) async {
    final l10n = await _l10n(layout);
    await _pump(tester, layout, viewer: const ClientViewer.signedIn());

    await endSessionThroughTheApp(tester);
    expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);
  });

  testClientLayouts('the pending-action prompt after sign-in', (
    tester,
    layout,
  ) async {
    final l10n = await _l10n(layout);
    final app = await _pump(tester, layout);
    await tapMainTab(tester, l10n.mainNavigationProfile);
    await tapVisible(
      tester,
      find.text((await _sharedL10n(layout)).registrationWallSignIn),
    );
    await tester.runAsync(
      () => sl<PendingIntentStore>().save(
        const PendingAction(type: PendingAction.createEventType),
      ),
    );

    await signInThroughTheApp(tester);

    expect(
      find.text(
        (await ClientAuthLocalizations.delegate.load(layout.locale))
            .pendingActionTitle(
              (await ClientEventsLocalizations.delegate.load(
                layout.locale,
              )).pendingActionCreateEvent,
            ),
      ),
      findsOneWidget,
    );
    expect(app.shows('MainNavigationRoute'), isTrue);
  });
}
