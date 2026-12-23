import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/register_app_objects.dart';

/// The tabs follow the sign-in and the sign-out: the guest wall of a tab gives
/// way to the screen of the signed-in user, and back.
const _en = Locale('en');

const _keptKey = 'notification_center_user-1';

Future<bool> _isKept(WidgetTester tester, String key) async =>
    await tester.runAsync(() => sl<SecureStorage>().containsKey(key: key)) ??
    false;

void main() {
  testWidgets('the Notifications tab shows the wall to a guest, the list '
      'after sign-in and the wall again after sign-out', (tester) async {
    final l10n = await ClientAppLocalizations.delegate.load(_en);
    final notifications = await ClientNotificationsLocalizations.delegate.load(
      _en,
    );
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
    );
    await tapMainTab(tester, l10n.mainNavigationNotifications);
    expect(find.text(notifications.notificationsWallTitle), findsOneWidget);

    await app.open(ClientAuthPaths.signInWith());
    await signInThroughTheApp(tester);

    expect(app.shows('NotificationsTabRoute'), isTrue);
    expect(find.text(notifications.notificationsWallTitle), findsNothing);

    await signOutThroughTheApp(tester);

    expect(app.shows('HomeTabRoute'), isTrue);
    await tapMainTab(tester, l10n.mainNavigationNotifications);
    expect(find.text(notifications.notificationsWallTitle), findsOneWidget);
  });

  group('the notifications kept on the device', () {
    Future<void> openNotifications(WidgetTester tester) async {
      final l10n = await ClientAppLocalizations.delegate.load(_en);
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await settleApp(tester);
      expect(await _isKept(tester, _keptKey), isTrue);
    }

    testWidgets('go at a log-out', (tester) async {
      await openNotifications(tester);

      await signOutThroughTheApp(tester);

      expect(await _isKept(tester, _keptKey), isFalse);
    });

    testWidgets('go when an account deletion is requested', (tester) async {
      await openNotifications(tester);

      tester
          .element(find.byType(Navigator).first)
          .read<NavigationBloc>()
          .add(NavigationEvent.accountDeletionRequested(DateTime(2027)));
      await settleApp(tester, seconds: 3);

      expect(await _isKept(tester, _keptKey), isFalse);
    });

    testWidgets('go at a start without a session', (tester) async {
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: (sl) async {
          await sl<SecureStorage>().write(key: _keptKey, value: '[]');
          await registerAppObjects(sl);
        },
      );
      await settleApp(tester);

      expect(await _isKept(tester, _keptKey), isFalse);
    });
  });

  group('the data export remembered on the device', () {
    const exportKey = 'data_export_id';
    const another = ClientViewer.signedIn(userId: 'user-2');
    late ClientProfileLocalizations profile;

    setUpAll(
      () async => profile = await ClientProfileLocalizations.delegate.load(_en),
    );

    /// The app starts on a device that remembers the export its user requested
    /// in an earlier run.
    Future<ClientAppHandle> start(WidgetTester tester) => pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.signedIn(),
      seed: (_) async {
        final export = await sampleDataExport.request();
        await sl<LocalStorage>().write(key: exportKey, value: export.id);
      },
    );

    Future<bool> isRemembered(WidgetTester tester) async =>
        await tester.runAsync(
          () => sl<LocalStorage>().containsKey(key: exportKey),
        ) ??
        false;

    int reads() => FakeCallControl.instance.calls(
      SampleDataExportRemoteDataSource.getOp,
    );

    /// The session ends and the person answers its dialog with [answer].
    Future<void> endSession(WidgetTester tester, String answer) async {
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, answer);
      await settleApp(tester);
    }

    /// The page asked for no export and offers a first request.
    Future<void> expectNoExport(ClientAppHandle app) async {
      await app.open(ClientProfilePaths.dataExport);
      expect(reads(), 0);
      expect(find.text(profile.dataExportRequest), findsOneWidget);
    }

    /// The page asked for the remembered export and shows it.
    Future<void> expectExport(ClientAppHandle app) async {
      await app.open(ClientProfilePaths.dataExport);
      expect(find.text(profile.dataExportTitle), findsOneWidget);
      expect(find.text(profile.dataExportRequest), findsNothing);
      expect(reads(), 1);
    }

    testWidgets('is found by the same person after a restart', (tester) async {
      await expectExport(await start(tester));
    });

    testWidgets('is found by the same person who signs in again after the '
        'session ended', (tester) async {
      final app = await start(tester);

      await endSession(tester, profile.sessionExpiredSignIn);
      await signInThroughTheApp(tester);

      await expectExport(app);
    });

    testWidgets('goes at a log-out: the next person asks for no export', (
      tester,
    ) async {
      final app = await start(tester);

      await signOutThroughTheApp(tester);
      expect(await isRemembered(tester), isFalse);

      await app.open(ClientAuthPaths.signInWith());
      await signInThroughTheApp(tester, account: another);
      await expectNoExport(app);
    });

    testWidgets('goes when another account signs in after the session ended', (
      tester,
    ) async {
      final app = await start(tester);

      await endSession(tester, profile.sessionExpiredSignIn);
      await signInThroughTheApp(tester, account: another);

      expect(await isRemembered(tester), isFalse);
      await expectNoExport(app);
    });

    testWidgets('goes when nobody signs in after the session ended', (
      tester,
    ) async {
      await start(tester);

      await endSession(tester, profile.sessionExpiredNotNow);

      expect(await isRemembered(tester), isFalse);
    });

    testWidgets('goes when an account deletion is requested', (tester) async {
      await start(tester);

      tester
          .element(find.byType(Navigator).first)
          .read<NavigationBloc>()
          .add(NavigationEvent.accountDeletionRequested(DateTime(2027)));
      await settleApp(tester, seconds: 3);

      expect(await isRemembered(tester), isFalse);
    });

    testWidgets('goes at a start without a session', (tester) async {
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerAppObjects,
        seed: (_) =>
            sl<LocalStorage>().write(key: exportKey, value: 'export-1'),
      );

      expect(await isRemembered(tester), isFalse);
    });
  });
}
