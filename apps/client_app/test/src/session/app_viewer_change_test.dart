import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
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
}
