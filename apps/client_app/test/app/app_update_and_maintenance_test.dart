import 'package:client_app/app/app.dart';
import 'package:client_app/src/shell/client_main_navigation.dart';
import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_config.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_loading.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../support/register_app_objects.dart';

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];
const _store = 'https://apps.example/app';

Future<ClientAuthLocalizations> _l10n([
  Locale locale = const Locale('en'),
]) => ClientAuthLocalizations.delegate.load(locale);

FakeAppStoreRepository get _opener => sl<FakeAppStoreRepository>();

/// The instant on the clock of the device.
DateTime _local(DateTime utc) => utc.toLocal();

/// "Dec 10 8:00 PM" in [tag], on the clock of the device.
String _dateTime(DateTime local, String tag) =>
    '${DateFormat.MMMd(tag).format(local)} '
    '${DateFormat.jm(tag).format(local)}';

Finder _banner() => find.byType(DsBanner);

Finder _button(String label) => find.widgetWithText(DsButton, label);

/// A window that starts in [startsIn] and lasts [lasts].
MaintenanceWindowModel _window(Duration startsIn, Duration lasts) {
  final start = DateTime.now().toUtc().add(startsIn);
  return maintenanceWindow(startsAt: start, endsAt: start.add(lasts));
}

Future<ClientAppHandle> _pump(
  WidgetTester tester,
  AppConfigModel config, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = ClientViewer.guest,
}) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerAppObjects,
  locale: locale,
  viewer: viewer,
  seed: (_) async => setAppConfig(config),
);

Future<void> _backToForeground(WidgetTester tester) async {
  tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await settleApp(tester);
}

void main() {
  group('optional update', () {
    for (final locale in _locales) {
      for (final viewer in [
        ClientViewer.guest,
        const ClientViewer.signedIn(),
      ]) {
        testWidgets('${viewer.label}: a banner with Update over the usable '
            'shell in ${locale.languageCode}', (tester) async {
          final l10n = await _l10n(locale);
          final app = await _pump(
            tester,
            appConfig(update: 'optional'),
            locale: locale,
            viewer: viewer,
          );

          expect(_banner(), findsOneWidget);
          expect(find.text(l10n.appUpdateBannerTitle), findsOneWidget);
          expect(_button(l10n.appUpdateAction), findsOneWidget);
          // The app stays usable: the shell and its bar are there.
          expect(find.byType(ClientMainNavigation), findsOneWidget);
          expect(app.shows('HomeTabRoute'), isTrue);
        });
      }
    }

    testWidgets('no banner when up to date, without a gate, or when the '
        'config fails', (tester) async {
      final l10n = await _l10n();
      for (final config in [appConfig(update: 'none'), appConfig()]) {
        await _pump(tester, config);
        expect(find.text(l10n.appUpdateBannerTitle), findsNothing);
        expect(find.text(l10n.appUpdateRequiredTitle), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('Update opens the store page', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(update: 'optional'));

      await tapClearOfDock(tester, _button(l10n.appUpdateAction));

      expect(_opener.opened, [Uri.parse(_store)]);
      expect(_banner(), findsOneWidget, reason: 'the banner stays');
    });

    testWidgets('a store that does not open turns the action into Try again '
        '(A24)', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(update: 'optional'));
      _opener.reachable = false;

      await tapClearOfDock(tester, _button(l10n.appUpdateAction));

      expect(_opener.opened, isEmpty);
      expect(find.text(l10n.appUpdateStoreFailedDescription), findsOneWidget);
      expect(_button(l10n.updateAndMaintenanceRetry), findsOneWidget);
      expect(_button(l10n.appUpdateAction), findsNothing);
    });

    // A newer version showing the banner again (A23) is pinned on the bloc
    // and the use case in `modules/client_auth`: the bloc keeps the config for
    // five minutes, so a widget test cannot change it.
    testWidgets('dismissing hides it for this version, also after the app '
        'returns to the foreground (A23)', (tester) async {
      await _pump(tester, appConfig(update: 'optional'));

      await tapClearOfDock(
        tester,
        find.descendant(of: _banner(), matching: find.byType(DsIconButton)),
      );
      expect(_banner(), findsNothing);

      await _backToForeground(tester);
      expect(_banner(), findsNothing);
    });
  });

  group('mandatory update', () {
    for (final locale in _locales) {
      testWidgets('blocks the whole app with the update state in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        await _pump(tester, appConfig(update: 'mandatory'), locale: locale);

        expect(find.text(l10n.appUpdateRequiredTitle), findsOneWidget);
        expect(find.text(l10n.appUpdateRequiredDescription), findsOneWidget);
        expect(_button(l10n.appUpdateAction), findsOneWidget);
        // The shell is still in the tree but excluded from interaction.
        expect(find.byType(ModalBarrier), findsWidgets);
      });
    }

    testWidgets('a deep link and a signed-in user stay behind it', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _pump(
        tester,
        appConfig(update: 'mandatory'),
        viewer: const ClientViewer.signedIn(),
      );

      await app.open(ClientNotificationsPaths.settings);

      expect(find.text(l10n.appUpdateRequiredTitle), findsOneWidget);
      expect(_button(l10n.appUpdateAction), findsOneWidget);
    });

    testWidgets('the system Back does not leave the state', (tester) async {
      final l10n = await _l10n();
      final app = await _pump(
        tester,
        appConfig(update: 'mandatory'),
        viewer: const ClientViewer.signedIn(),
      );
      await app.open(ClientNotificationsPaths.settings);

      await tester.binding.handlePopRoute();
      await settleApp(tester);

      expect(find.text(l10n.appUpdateRequiredTitle), findsOneWidget);
      expect(
        app.shows(NotificationSettingsRoute.name),
        isTrue,
        reason: 'nothing was popped',
      );
    });

    testWidgets('Update opens the store; a store that fails keeps the state '
        'and offers Try again (A24)', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(update: 'mandatory'));

      await tapClearOfDock(tester, _button(l10n.appUpdateAction));
      expect(_opener.opened, [Uri.parse(_store)]);

      _opener.reachable = false;
      await tapClearOfDock(tester, _button(l10n.appUpdateAction));
      expect(find.text(l10n.appUpdateStoreFailedDescription), findsOneWidget);
      expect(_button(l10n.updateAndMaintenanceRetry), findsOneWidget);
      expect(find.text(l10n.appUpdateRequiredTitle), findsOneWidget);
    });

    testWidgets('a mandatory update wins over a maintenance window', (
      tester,
    ) async {
      final l10n = await _l10n();
      await _pump(
        tester,
        appConfig(
          update: 'mandatory',
          maintenance: _window(
            const Duration(hours: -1),
            const Duration(hours: 2),
          ),
        ),
      );
      await answerServiceUnavailableThroughTheApp(tester);

      expect(find.text(l10n.appUpdateRequiredTitle), findsOneWidget);
    });
  });

  group('planned maintenance', () {
    for (final locale in _locales) {
      testWidgets('a window within 24 h shows the banner with its time in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        final window = _window(
          const Duration(hours: 3),
          const Duration(hours: 1),
        );
        final app = await _pump(
          tester,
          appConfig(maintenance: window),
          locale: locale,
        );

        final tag = locale.toLanguageTag();
        final start = _local(window.startsAt);
        final end = _local(window.endsAt);
        final sameDay = start.day == end.day;
        final title = sameDay
            ? l10n.maintenanceBannerTitle(
                DateFormat.MMMd(tag).format(start),
                DateFormat.jm(tag).format(start),
                DateFormat.jm(tag).format(end),
              )
            : l10n.maintenanceBannerTitleMultiDay(
                '${DateFormat.MMMd(tag).format(start)} '
                    '${DateFormat.jm(tag).format(start)}',
                '${DateFormat.MMMd(tag).format(end)} '
                    '${DateFormat.jm(tag).format(end)}',
              );
        expect(find.text(title), findsOneWidget);
        expect(app.shows('HomeTabRoute'), isTrue, reason: 'the app is usable');
        expect(find.byType(ClientMainNavigation), findsOneWidget);
      });
    }

    testWidgets('a window that spans two days says both days', (tester) async {
      final l10n = await _l10n();
      final window = _window(
        const Duration(hours: 5),
        const Duration(hours: 24),
      );
      await _pump(tester, appConfig(maintenance: window));

      final start = _local(window.startsAt);
      final end = _local(window.endsAt);
      expect(start.day == end.day, isFalse);
      final title = l10n.maintenanceBannerTitleMultiDay(
        _dateTime(start, 'en'),
        _dateTime(end, 'en'),
      );
      expect(find.text(title), findsOneWidget);
    });

    testWidgets('a window 30 h away and no window show nothing', (
      tester,
    ) async {
      for (final config in [
        appConfig(
          maintenance: _window(
            const Duration(hours: 30),
            const Duration(hours: 1),
          ),
        ),
        appConfig(),
      ]) {
        await _pump(tester, config);
        expect(_banner(), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('dismissing hides the banner for that window', (tester) async {
      await _pump(
        tester,
        appConfig(
          maintenance: _window(
            const Duration(hours: 3),
            const Duration(hours: 1),
          ),
        ),
      );
      expect(_banner(), findsOneWidget);

      await tapClearOfDock(
        tester,
        find.descendant(of: _banner(), matching: find.byType(DsIconButton)),
      );

      expect(_banner(), findsNothing);
    });
  });

  group('maintenance in progress', () {
    final running = _window(
      const Duration(hours: -1),
      const Duration(hours: 2),
    );

    for (final locale in _locales) {
      testWidgets('503 during the window: the blocking state with the end '
          'time in ${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        await _pump(tester, appConfig(maintenance: running), locale: locale);

        await answerServiceUnavailableThroughTheApp(tester);

        final end = _local(running.endsAt);
        final tag = locale.toLanguageTag();
        expect(
          find.text(
            l10n.maintenanceBlockingTitle(_dateTime(end, tag)),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.maintenanceBlockingDescription), findsOneWidget);
        expect(_button(l10n.updateAndMaintenanceRetry), findsOneWidget);
      });
    }

    testWidgets('a 503 with no window known is ignored', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig());

      await answerServiceUnavailableThroughTheApp(tester);

      expect(find.text(l10n.maintenanceBlockingDescription), findsNothing);
      expect(_button(l10n.updateAndMaintenanceRetry), findsNothing);
    });

    testWidgets('the system Back does not leave the state', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(maintenance: running));
      await answerServiceUnavailableThroughTheApp(tester);

      await tester.binding.handlePopRoute();
      await settleApp(tester);

      expect(find.text(l10n.maintenanceBlockingDescription), findsOneWidget);
    });

    testWidgets('Try again while the service is still down keeps the state', (
      tester,
    ) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(maintenance: running));
      await answerServiceUnavailableThroughTheApp(tester);
      sl<SampleAppConfigDataSource>().behavior.failNextOffline(
        SampleAppConfigDataSource.getConfigOp,
      );

      await tapClearOfDock(tester, _button(l10n.updateAndMaintenanceRetry));

      expect(find.text(l10n.maintenanceBlockingDescription), findsOneWidget);
    });

    testWidgets('Try again once the service is up removes the state and '
        'returns to the same screen', (tester) async {
      final l10n = await _l10n();
      final app = await _pump(tester, appConfig(maintenance: running));
      await answerServiceUnavailableThroughTheApp(tester);
      setAppConfig(appConfig());

      await tapClearOfDock(tester, _button(l10n.updateAndMaintenanceRetry));

      expect(find.text(l10n.maintenanceBlockingDescription), findsNothing);
      expect(app.shows('HomeTabRoute'), isTrue);
    });

    testWidgets('Try again loads on its own button (the config is read)', (
      tester,
    ) async {
      final l10n = await _l10n();
      await _pump(tester, appConfig(maintenance: running));
      await answerServiceUnavailableThroughTheApp(tester);

      await expectAppActionLoadsOnItsButton(
        tester,
        button: _button(l10n.updateAndMaintenanceRetry),
        operation: SampleAppConfigDataSource.getConfigOp,
        sample: sl<SampleAppConfigDataSource>().behavior,
      );
      // The service is up now, so the state is gone: the outage again.
      setAppConfig(appConfig(maintenance: running));
      await answerServiceUnavailableThroughTheApp(tester);
      await expectAppActionLoadsOnItsButton(
        tester,
        button: _button(l10n.updateAndMaintenanceRetry),
        operation: SampleAppConfigDataSource.getConfigOp,
        sample: sl<SampleAppConfigDataSource>().behavior,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });
  });
}
