// The real center view, hosted the way the Notifications tab hosts it, on the
// real bloc, use cases and repository; only the data sources are samples.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:client_notifications/src/features/notification_center/presentation/widgets/notification_center_view.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RefreshProgressIndicator;
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../support/notification_center_host.dart';

SampleNotificationDataSource get _server => sl<SampleNotificationDataSource>();

Finder get _items => find.byType(NotificationItem);

Finder _item(String title) => find.widgetWithText(NotificationItem, title);

/// The count the tab badge shows.
int _badge(WidgetTester tester) => tester
    .element(find.byType(NotificationCenterView))
    .read<NotificationBadgeBloc>()
    .state
    .unread;

Future<ClientNotificationsLocalizations> _l10n([String language = 'en']) =>
    ClientNotificationsLocalizations.delegate.load(Locale(language));

Future<void> _start(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  void Function(SampleNotificationDataSource server)? seed,
}) async {
  final env = await ClientFakeEnvironment.create();
  addTearDown(env.dispose);
  seed?.call(_server);
  await pumpClientRoutes(
    tester,
    routes: notificationCenterHostRoutes,
    path: notificationCenterHostPath,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

void main() {
  testWidgets('the sample entries are listed, unread ones marked', (
    tester,
  ) async {
    await _start(tester);
    expect(_item('New sign-in'), findsOneWidget);
    expect(
      tester.widget<NotificationItem>(_item('New sign-in')).read,
      isFalse,
    );
    expect(
      tester.widget<NotificationItem>(_item('Profile updated')).read,
      isTrue,
    );
  });

  testWidgets('reading one item updates the badge', (tester) async {
    await _start(tester);
    expect(_badge(tester), 3);
    await tester.tap(_item('New sign-in'));
    await settleClient(tester);
    expect(_badge(tester), 2);
    expect(tester.widget<NotificationItem>(_item('New sign-in')).read, isTrue);
  });

  testWidgets('read all marks every item and clears the badge', (tester) async {
    await _start(tester);
    final l10n = await _l10n();
    await tester.tap(find.text(l10n.notificationsMarkAllRead).first);
    await settleClient(tester);
    expect(_badge(tester), 0);
    expect(
      tester.widgetList<NotificationItem>(_items).every((item) => item.read),
      isTrue,
    );
  });

  testWidgets('a read all made offline says so and keeps the badge', (
    tester,
  ) async {
    await _start(tester);
    final l10n = await _l10n();
    _server.calls.failNextOffline(SampleNotificationDataSource.markAllReadOp);
    await tester.tap(find.text(l10n.notificationsMarkAllRead).first);
    await settleClient(tester);
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text(l10n.notificationsMarkAllFailed), findsNothing);
    expect(_badge(tester), 3);
  });

  testWidgets('pull to refresh gives the badge an unchanged count too, and '
      'its spinner ends with the answer', (tester) async {
    await _start(tester);
    tester
        .element(find.byType(NotificationCenterView))
        .read<NotificationBadgeBloc>()
        .add(const NotificationBadgeEvent.countRead(9));
    await settleClient(tester);
    expect(_badge(tester), 9);
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    await settleClient(tester);
    expect(_badge(tester), 3);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('an empty list says so', (tester) async {
    await _start(tester, seed: (server) => server.clear());
    final l10n = await _l10n();
    expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
    expect(_items, findsNothing);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _server.calls.failNextOffline(SampleNotificationDataSource.listOp);
    await pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterHostPath,
    );
    final l10n = await _l10n();
    expect(find.text(l10n.notificationsLoadFailedTitle), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);
    await tester.tap(find.text(l10n.notificationsRetry));
    await settleClient(tester);
    expect(_item('New sign-in'), findsOneWidget);
  });

  testWidgets('a long list loads the next page at the end', (tester) async {
    await _start(tester, seed: (server) => server.seed(45));
    final before = _server.calls.calls(SampleNotificationDataSource.listOp);
    await tester.drag(
      find.byType(ListView).first,
      const Offset(0, -6000),
    );
    await settleClient(tester);
    expect(
      _server.calls.calls(SampleNotificationDataSource.listOp),
      greaterThan(before),
    );
  });

  testWidgets('texts follow the interface language', (tester) async {
    await _start(tester, locale: const Locale('ru'));
    expect(_item('Новый вход'), findsOneWidget);
  });

  testWidgets('320 wide with double text does not overflow', (tester) async {
    await _start(
      tester,
      locale: const Locale('kk'),
      size: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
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
      testWidgets('the list and its header lay out [${layout.name}]', (
        tester,
      ) async {
        await _start(tester, size: layout.size);

        expect(tester.takeException(), isNull);
        expect(_items, findsWidgets);
      });
    }

    testWidgets('a phone in landscape at 200 % text keeps rows of the list', (
      tester,
    ) async {
      await _start(tester, size: clientPhoneLandscapeSize, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(_items, findsWidgets);
    });
  });
}
