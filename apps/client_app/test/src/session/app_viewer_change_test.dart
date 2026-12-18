import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The tabs follow the sign-in and the sign-out: the guest wall of a tab gives
/// way to the screen of the signed-in user, and back.
const _en = Locale('en');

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
      registerApp: registerSessionObjects,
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
}
