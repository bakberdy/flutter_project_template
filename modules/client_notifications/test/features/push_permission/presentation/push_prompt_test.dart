// The push explanation and the denied banner above the center list, on the
// device side fake.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/notification_center_host.dart';

Future<ClientNotificationsLocalizations> _l10n() =>
    ClientNotificationsLocalizations.delegate.load(const Locale('en'));

Future<void> _start(WidgetTester tester) async {
  final env = await ClientFakeEnvironment.create();
  addTearDown(env.dispose);
  await pumpClientRoutes(
    tester,
    routes: notificationCenterHostRoutes,
    path: notificationCenterWithPushHostPath,
  );
}

void main() {
  testWidgets('before the first answer the explanation is shown', (
    tester,
  ) async {
    await _start(tester);
    final l10n = await _l10n();
    expect(find.text(l10n.pushExplainTitle), findsOneWidget);
    expect(sl<FakePushRepository>().dialogsShown, 0);
  });

  testWidgets('turning on opens the system dialog once and hides the text', (
    tester,
  ) async {
    await _start(tester);
    final l10n = await _l10n();
    await tester.tap(find.text(l10n.pushExplainEnable));
    await settleClient(tester);
    expect(sl<FakePushRepository>().dialogsShown, 1);
    expect(find.text(l10n.pushExplainTitle), findsNothing);
  });

  testWidgets('"Not now" hides it without asking the system', (tester) async {
    await _start(tester);
    final l10n = await _l10n();
    await tester.tap(find.text(l10n.pushExplainLater));
    await settleClient(tester);
    expect(sl<FakePushRepository>().dialogsShown, 0);
    expect(find.text(l10n.pushExplainTitle), findsNothing);
  });

  testWidgets('denied in the system: a banner links to its settings', (
    tester,
  ) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    sl<FakePushRepository>().osPermission = PushPermission.denied;
    await pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterWithPushHostPath,
    );
    final l10n = await _l10n();
    expect(find.text(l10n.pushDeniedTitle), findsOneWidget);
    await tester.tap(find.text(l10n.pushDeniedOpenSettings));
    await settleClient(tester);
    expect(sl<FakePushRepository>().settingsOpened, 1);
  });

  testWidgets('without a push provider nothing about push is shown', (
    tester,
  ) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    sl<FakePushRepository>().available = false;
    await pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterWithPushHostPath,
    );
    final l10n = await _l10n();
    expect(find.text(l10n.pushExplainTitle), findsNothing);
    expect(find.text(l10n.pushDeniedTitle), findsNothing);
  });
}
