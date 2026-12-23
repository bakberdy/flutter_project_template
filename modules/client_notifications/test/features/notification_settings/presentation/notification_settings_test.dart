// The notification settings screen on the sample data source.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';

SampleNotificationSettingsDataSource get _server =>
    sl<SampleNotificationSettingsDataSource>();

Future<ClientNotificationsLocalizations> _l10n() =>
    ClientNotificationsLocalizations.delegate.load(const Locale('en'));

Future<void> _start(
  WidgetTester tester, {
  double textScale = 1,
  Size size = clientPhoneSize,
}) async {
  final env = await ClientFakeEnvironment.create();
  addTearDown(env.dispose);
  await pumpClientRoutes(
    tester,
    routes: clientNotificationsRoutes,
    path: ClientNotificationsPaths.settings,
    textScale: textScale,
    size: size,
  );
}

void main() {
  testWidgets('optional kinds are checkboxes or switches, locked ones on', (
    tester,
  ) async {
    await _start(tester);
    final l10n = await _l10n();
    expect(find.text(l10n.notificationKindAccount), findsOneWidget);
    expect(find.text(l10n.notificationKindGeneral), findsOneWidget);
    expect(find.text(l10n.notificationKindSystem), findsOneWidget);
    expect(find.text(l10n.notificationKindSecurity), findsOneWidget);
    expect(find.text(l10n.notificationSettingsAlwaysOn), findsNWidgets(2));
  });

  testWidgets('an optional kind is switched off', (tester) async {
    await _start(tester);
    final l10n = await _l10n();
    await tester.tap(find.text(l10n.notificationKindGeneral));
    await settleClient(tester);
    expect(_server.updates, ['general:false']);
  });

  testWidgets('a change made offline says so and the kind stays on', (
    tester,
  ) async {
    await _start(tester);
    final l10n = await _l10n();
    _server.calls.failNextOffline(
      SampleNotificationSettingsDataSource.updateOp,
    );
    await tester.tap(find.text(l10n.notificationKindGeneral));
    await settleClient(tester);
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text(l10n.notificationSettingsSaveFailed), findsNothing);
    expect(_server.updates, isEmpty);
  });

  group('accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await _start(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      await _start(tester, textScale: 2);

      expect(tester.takeException(), isNull);
    });
  });

  group('windows', () {
    for (final layout in clientWindowLayouts) {
      testWidgets('lays out without overflow [${layout.name}]', (
        tester,
      ) async {
        await _start(tester, size: layout.size);

        expect(tester.takeException(), isNull);
      });
    }
  });
}
