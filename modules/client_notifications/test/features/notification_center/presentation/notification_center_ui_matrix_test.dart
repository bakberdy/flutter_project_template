// BRQ-10 S3, A6, A9, A10, R1, R6, AC9-AC12, AC16, AC17 and Story 110.1 on the
// real center view (hosted the way the Notifications tab hosts it), the real
// bloc, use cases and repository; only the remote data source is a fake.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

import '../../../support/notification_center_host.dart';
import '../../../support/notification_type_cases.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);

/// A viewer sees the list when signed in; a guest has no account to read
/// (the registration wall of the tab is tested in `apps/client_app`).
final _viewerMatrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the notification list',
    brq: 'BRQ-10 S3 step 1, 4.2 (signed-in user)',
    when: {_member, _unverifiedPhone},
    finder: () => find.byType(NotificationItem),
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq: 'BRQ-10 AC16 (a guest is served nothing)',
    when: {_guest},
    finder: () => find.byType(DsStateView),
  ),
];

late ClientNotificationsLocalizations _en;

Future<ClientNotificationsLocalizations> _l10n(String language) =>
    ClientNotificationsLocalizations.delegate.load(Locale(language));

FakeNotificationRemoteDataSource get _server =>
    sl<FakeNotificationRemoteDataSource>();

Finder get _items => find.byType(NotificationItem);

Finder _item(String title) => find.widgetWithText(NotificationItem, title);

Finder _markAll(ClientNotificationsLocalizations l10n) =>
    find.widgetWithText(DsButton, l10n.notificationsMarkAllRead);

Finder get _retry => find.descendant(
  of: find.byType(DsStateView),
  matching: find.byType(DsButton),
);

List<NotificationItem> _shown(WidgetTester tester) =>
    tester.widgetList<NotificationItem>(_items).toList();

void main() {
  setUpAll(() async => _en = await _l10n('en'));

  Future<ClientTestRouter> start(
    WidgetTester tester, {
    ClientViewer viewer = _member,
    Locale locale = const Locale('en'),
    Size size = clientPhoneSize,
    double textScale = 1,
    void Function(FakeNotificationRemoteDataSource server)? seed,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    if (seed != null) seed(_server);
    return pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterHostPath,
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in const [_guest, _member, _unverifiedPhone]) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await start(
            tester,
            viewer: viewer,
            locale: locale,
            seed: (server) => server.add(),
          );
          expectShownWhen(_viewerMatrix, viewer);
        });
      }
    }

    testWidgets('a guest is served no item and sends no write request', (
      tester,
    ) async {
      await start(tester, viewer: _guest, seed: (server) => server.add());
      expect(_items, findsNothing);
      final calls = FakeCallControl.instance;
      expect(calls.calls(FakeNotificationRemoteDataSource.markReadOp), 0);
      expect(calls.calls(FakeNotificationRemoteDataSource.markAllReadOp), 0);
    });
  });

  group('opened again (BRQ-10 S1, AC9)', () {
    /// Another page covers the center, then Back: the person is on the tab
    /// again, as after leaving it for another tab.
    Future<void> coverAndReturn(
      WidgetTester tester, {
      required void Function() whileCovered,
    }) async {
      final navigator =
          tester.state<NavigatorState>(
            find.byType(Navigator).first,
          )..push(
            PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
          );
      await settleClient(tester);
      whileCovered();
      navigator.pop();
      await settleClient(tester);
    }

    testWidgets('the new items and the tab count show without pulling', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) => server.add(id: 'a', title: 'Old'),
      );
      expect(_item('Old'), findsOneWidget);
      expect(sl<NotificationUnreadTracker>().count, 1);

      await coverAndReturn(
        tester,
        whileCovered: () => _server
          ..add(id: 'b', title: 'Newer')
          ..add(id: 'c', title: 'Newest'),
      );

      expect(_item('Old'), findsOneWidget);
      expect(_item('Newer'), findsOneWidget);
      expect(_item('Newest'), findsOneWidget);
      expect(sl<NotificationUnreadTracker>().count, 3);
    });
  });

  group('every type with its text, glyph, read state and target', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final type in notificationTypeCases) {
        testWidgets(
          '${type.code} ${type.key} in ${locale.languageCode} (${type.brq})',
          (tester) async {
            final shell = await start(
              tester,
              locale: locale,
              seed: (server) => server.add(
                id: 'n-1',
                type: type.key,
                title: 'Title of ${type.code}',
                message: 'Message of ${type.code}',
                eventTitle: 'Event of ${type.code}',
                targetType: type.targetType,
                requestId: type.requestId,
                decisionId: type.decisionId,
              ),
            );
            // The settings target opens a real route above the host.
            final item = find.widgetWithText(
              NotificationItem,
              'Title of ${type.code}',
              skipOffstage: false,
            );
            expect(item, findsOneWidget);
            expect(find.text('Message of ${type.code}'), findsOneWidget);
            expect(find.text('Event of ${type.code}'), findsOneWidget);
            final widget = tester.widget<NotificationItem>(item);
            expect(widget.type, type.glyph, reason: 'glyph of ${type.key}');
            expect(widget.read, isFalse, reason: 'a new item is unread');

            await tester.tap(item);
            await settleClient(tester);

            expect(_server.markedRead, [
              'n-1',
            ], reason: 'the tap marks it read');
            expect(
              tester.widget<NotificationItem>(item).read,
              isTrue,
              reason: 'the item shows as read',
            );
            expect(
              shell.pushedPaths.where((path) => path != type.opens),
              isEmpty,
              reason: 'nothing but the target opens',
            );
            if (type.opens == null) {
              expect(shell.pushedPaths, isEmpty);
            } else {
              expect(shell.pushedPaths, [type.opens]);
            }
            expect(sl<NotificationUnreadTracker>().count, 0);
          },
        );
      }
    }

    testWidgets('a request target without an id opens My requests (A10)', (
      tester,
    ) async {
      final shell = await start(
        tester,
        seed: (server) => server.add(
          type: 'join_request_decided',
          targetType: 'request',
          eventId: null,
        ),
      );
      await tester.tap(_items);
      await settleClient(tester);
      expect(shell.pushedPaths, [ClientProfilePaths.myRequests]);
    });

    testWidgets('an item without a target opens nothing but is read', (
      tester,
    ) async {
      final shell = await start(
        tester,
        seed: (server) =>
            server.add(targetType: 'none', eventId: null, eventTitle: null),
      );
      await tester.tap(_items);
      await settleClient(tester);
      expect(shell.pushedPaths, isEmpty);
      expect(_server.markedRead, hasLength(1));
    });

    testWidgets('a read item is opened without a second mark-read request', (
      tester,
    ) async {
      final shell = await start(
        tester,
        seed: (server) => server.add(isRead: true),
      );
      expect(tester.widget<NotificationItem>(_items).read, isTrue);
      await tester.tap(_items);
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationRemoteDataSource.markReadOp,
        ),
        0,
      );
      expect(shell.pushedPaths, [ClientEventsPaths.eventPageOf('e-1')]);
    });

    testWidgets('a failed mark-read never blocks the target (D6)', (
      tester,
    ) async {
      final shell = await start(tester, seed: (server) => server.add());
      FakeCallControl.instance.failNext(
        FakeNotificationRemoteDataSource.markReadOp,
      );
      await tester.tap(_items);
      await settleClient(tester);
      expect(shell.pushedPaths, [ClientEventsPaths.eventPageOf('e-1')]);
    });

    testWidgets('a double tap sends one mark-read request', (tester) async {
      await start(tester, seed: (server) => server.add());
      FakeCallControl.instance.hold(
        FakeNotificationRemoteDataSource.markReadOp,
      );
      await tester.tap(_items);
      await tester.pump();
      await tester.tap(_items, warnIfMissed: false);
      await tester.pump();
      FakeCallControl.instance.release(
        FakeNotificationRemoteDataSource.markReadOp,
      );
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationRemoteDataSource.markReadOp,
        ),
        1,
      );
    });
  });

  group('unread and read, grouping, order', () {
    testWidgets('unread items are highlighted, read ones are not', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a', title: 'Unread one')
          ..add(
            id: 'b',
            title: 'Read one',
            isRead: true,
            ago: const Duration(minutes: 5),
          ),
      );
      expect(
        tester.widget<NotificationItem>(_item('Unread one')).read,
        isFalse,
      );
      expect(
        tester.widget<NotificationItem>(_item('Read one')).read,
        isTrue,
      );
    });

    testWidgets('Today and Earlier, newest first (S3 step 1)', (tester) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'old', title: 'Two days ago', ago: const Duration(days: 2))
          ..add(
            id: 'older',
            title: 'Five days ago',
            ago: const Duration(days: 5),
          )
          ..add(id: 'new', title: 'Just now')
          ..add(
            id: 'newer',
            title: 'Minutes ago',
            ago: const Duration(minutes: 3),
          ),
      );
      expect(find.text(_en.notificationsToday), findsOneWidget);
      expect(find.text(_en.notificationsEarlier), findsOneWidget);
      expect(
        _shown(tester).map((item) => item.title),
        ['Just now', 'Minutes ago', 'Two days ago', 'Five days ago'],
      );
      final today = tester.getTopLeft(find.text(_en.notificationsToday)).dy;
      final earlier = tester.getTopLeft(find.text(_en.notificationsEarlier)).dy;
      expect(today, lessThan(earlier));
      expect(
        tester.getTopLeft(_item('Minutes ago')).dy,
        lessThan(earlier),
        reason: 'today items sit above the Earlier header',
      );
    });

    testWidgets('only today: no Earlier header', (tester) async {
      await start(tester, seed: (server) => server.add());
      expect(find.text(_en.notificationsToday), findsOneWidget);
      expect(find.text(_en.notificationsEarlier), findsNothing);
    });

    testWidgets('only earlier: no Today header', (tester) async {
      await start(
        tester,
        seed: (server) => server.add(ago: const Duration(days: 3)),
      );
      expect(find.text(_en.notificationsEarlier), findsOneWidget);
      expect(find.text(_en.notificationsToday), findsNothing);
    });

    testWidgets('the same grouping in Russian', (tester) async {
      final ru = await _l10n('ru');
      await start(
        tester,
        locale: const Locale('ru'),
        seed: (server) => server
          ..add(id: 'a')
          ..add(id: 'b', ago: const Duration(days: 4)),
      );
      expect(find.text(ru.notificationsToday), findsOneWidget);
      expect(find.text(ru.notificationsEarlier), findsOneWidget);
    });

    testWidgets('today shows the clock time (S3)', (tester) async {
      await start(tester, seed: (server) => server.add());
      expect(find.textContaining(RegExp(r'^\d{2}:\d{2}$')), findsOneWidget);
    });

    testWidgets('an item older than 30 days is not listed (AC10)', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'fresh', title: 'Fresh', ago: const Duration(days: 29))
          ..add(id: 'stale', title: 'Stale', ago: const Duration(days: 31)),
      );
      expect(_item('Fresh'), findsOneWidget);
      expect(_item('Stale'), findsNothing);
    });
  });

  group('the unread badge', () {
    testWidgets('counts unread items without N9 chat items (AC17)', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'c1', type: 'chat_message', targetType: 'chat')
          ..add(id: 'c2', type: 'chat_message', targetType: 'chat')
          ..add(id: 'n4'),
      );
      expect(sl<NotificationUnreadTracker>().count, 1);
    });

    testWidgets('three unread items show 3; a tap on N4 lowers it (AC9)', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a', title: 'Item A')
          ..add(id: 'b', ago: const Duration(minutes: 1))
          ..add(id: 'c', ago: const Duration(minutes: 2)),
      );
      final tracker = sl<NotificationUnreadTracker>();
      expect(tracker.count, 3);
      await tester.tap(_item('Item A'));
      await settleClient(tester);
      expect(tracker.count, 2);
    });

    testWidgets('the exact count above 99 is kept for the "99+" badge', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) {
          for (var i = 0; i < 120; i++) {
            server.add(
              id: 'n-$i',
              ago: Duration(minutes: i),
            );
          }
        },
      );
      expect(sl<NotificationUnreadTracker>().count, 120);
    });

    testWidgets('read items do not count', (tester) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a', isRead: true)
          ..add(id: 'b'),
      );
      expect(sl<NotificationUnreadTracker>().count, 1);
    });
  });

  group('mark all as read', () {
    testWidgets('reads every item and clears the badge', (tester) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a')
          ..add(id: 'b', ago: const Duration(minutes: 1))
          ..add(id: 'c', type: 'chat_message', targetType: 'chat'),
      );
      await tester.tap(_markAll(_en));
      await settleClient(tester);
      expect(_shown(tester).every((item) => item.read), isTrue);
      expect(sl<NotificationUnreadTracker>().count, 0);
      expect(_server.badgeCount, 0);
    });

    testWidgets('is absent when nothing is unread', (tester) async {
      await start(tester, seed: (server) => server.add(isRead: true));
      expect(_markAll(_en), findsNothing);
    });

    testWidgets('is on while something is unread', (tester) async {
      await start(tester, seed: (server) => server.add());
      expect(tester.widget<DsButton>(_markAll(_en)).onPressed, isNotNull);
    });

    testWidgets('loads on its own button and succeeds', (tester) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a')
          ..add(id: 'b', ago: const Duration(minutes: 1)),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _markAll(_en),
        operation: FakeNotificationRemoteDataSource.markAllReadOp,
      );
      expect(_shown(tester).every((item) => item.read), isTrue);
    });

    testWidgets('loads on its own button and fails', (tester) async {
      await start(
        tester,
        seed: (server) => server
          ..add(id: 'a')
          ..add(id: 'b', ago: const Duration(minutes: 1)),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _markAll(_en),
        operation: FakeNotificationRemoteDataSource.markAllReadOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(
        _shown(tester).every((item) => !item.read),
        isTrue,
        reason: 'a failed request keeps the items unread',
      );
      expect(sl<NotificationUnreadTracker>().count, 2);
    });

    testWidgets('a failure tells the user in a Snackbar', (tester) async {
      await start(tester, seed: (server) => server.add());
      FakeCallControl.instance.failNext(
        FakeNotificationRemoteDataSource.markAllReadOp,
      );
      await tester.tap(_markAll(_en));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(_en.notificationsMarkAllFailed), findsOneWidget);
    });
  });

  group('the header', () {
    testWidgets('has the settings entry and no bell (R10, S3 step 3)', (
      tester,
    ) async {
      final shell = await start(tester, seed: (server) => server.add());
      expect(
        find.byWidgetPredicate(
          (widget) => widget is DsIcon && widget.icon == DsIcons.bell,
        ),
        findsNothing,
      );
      await tester.tap(find.bySemanticsLabel(_en.notificationSettingsOpen));
      await settleClient(tester);
      expect(shell.pushedPaths, [ClientNotificationsPaths.settings]);
    });
  });

  group('screen states', () {
    testWidgets('first load shows a spinner and no item', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _server.add();
      FakeCallControl.instance.hold(FakeNotificationRemoteDataSource.listOp);
      await pumpClientRoutes(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterHostPath,
      );
      expect(find.byType(DsProgress), findsOneWidget);
      expect(_items, findsNothing);
      FakeCallControl.instance.release(FakeNotificationRemoteDataSource.listOp);
      await settleClient(tester);
      expect(find.byType(DsProgress), findsNothing);
      expect(_items, findsOneWidget);
    });

    testWidgets('empty: "Nothing new yet" and no mark-all action (A9)', (
      tester,
    ) async {
      await start(tester);
      expect(find.text(_en.notificationsEmptyTitle), findsOneWidget);
      expect(find.text(_en.notificationsEmptyDescription), findsOneWidget);
      expect(_items, findsNothing);
      expect(_markAll(_en), findsNothing);
    });

    testWidgets('empty in Russian and Kazakh', (tester) async {
      for (final language in const ['ru', 'kk']) {
        final l10n = await _l10n(language);
        await start(tester, locale: Locale(language));
        expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
      }
    });

    testWidgets('error with Retry; the retry succeeds', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _server.add();
      FakeCallControl.instance.failNext(
        FakeNotificationRemoteDataSource.listOp,
      );
      await pumpClientRoutes(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterHostPath,
      );
      expect(find.text(_en.notificationsLoadFailedTitle), findsOneWidget);
      expect(_items, findsNothing);
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry,
        operation: FakeNotificationRemoteDataSource.listOp,
      );
      expect(_items, findsOneWidget);
      expect(find.byType(DsStateView), findsNothing);
    });

    testWidgets('error with Retry; the retry fails again', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeNotificationRemoteDataSource.listOp,
      );
      await pumpClientRoutes(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterHostPath,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry,
        operation: FakeNotificationRemoteDataSource.listOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_en.notificationsLoadFailedTitle), findsOneWidget);
    });

    testWidgets(
      'offline with nothing kept: the error state, no offline banner',
      (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        FakeCallControl.instance.failNextOffline(
          FakeNotificationRemoteDataSource.listOp,
        );
        await pumpClientRoutes(
          tester,
          routes: notificationCenterHostRoutes,
          path: notificationCenterHostPath,
        );
        expect(find.text(_en.notificationsLoadFailedTitle), findsOneWidget);
        expect(find.text(_en.notificationsOfflineBanner), findsNothing);
      },
    );

    testWidgets(
      'offline with a kept list: the list and an offline banner (A9)',
      (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        _server.add(title: 'Kept item');
        await pumpClientRoutes(
          tester,
          routes: notificationCenterHostRoutes,
          path: notificationCenterHostPath,
        );
        expect(find.text(_en.notificationsOfflineBanner), findsNothing);
        // The app is opened again without a network.
        FakeCallControl.instance.failNextOffline(
          FakeNotificationRemoteDataSource.listOp,
        );
        await pumpClientRoutes(
          tester,
          routes: notificationCenterHostRoutes,
          path: notificationCenterHostPath,
        );
        expect(find.text(_en.notificationsOfflineBanner), findsOneWidget);
        expect(_item('Kept item'), findsOneWidget);
        expect(find.byType(DsStateView), findsNothing);
      },
    );

    testWidgets('pull to refresh that fails keeps the content', (
      tester,
    ) async {
      await start(tester, seed: (server) => server.add(title: 'Stays'));
      FakeCallControl.instance.failNext(
        FakeNotificationRemoteDataSource.listOp,
      );
      await tester.fling(_items.first, const Offset(0, 400), 1000);
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeNotificationRemoteDataSource.listOp),
        2,
      );
      expect(_item('Stays'), findsOneWidget);
      expect(find.byType(DsStateView), findsNothing);
    });

    testWidgets('pull to refresh brings the new item', (tester) async {
      await start(tester, seed: (server) => server.add(title: 'Old one'));
      _server.add(id: 'new', title: 'New one');
      await tester.fling(_items.first, const Offset(0, 400), 1000);
      await settleClient(tester);
      expect(_item('New one'), findsOneWidget);
      expect(_item('Old one'), findsOneWidget);
    });

    testWidgets('an empty center can be pulled to refresh', (tester) async {
      await start(tester);
      _server.add(title: 'Arrived');
      await tester.fling(
        find.byType(DsStateView),
        const Offset(0, 400),
        1000,
      );
      await settleClient(tester);
      expect(_item('Arrived'), findsOneWidget);
    });
  });

  group('pagination', () {
    testWidgets('reads every page and the last item is reachable', (
      tester,
    ) async {
      await start(
        tester,
        seed: (server) {
          for (var i = 0; i < 120; i++) {
            server.add(
              id: 'n-$i',
              title: 'Item $i',
              ago: Duration(minutes: i),
            );
          }
        },
      );
      expect(
        FakeCallControl.instance.calls(FakeNotificationRemoteDataSource.listOp),
        3,
        reason: '120 items at 50 a page',
      );
      await tester.scrollUntilVisible(
        _item('Item 119'),
        400,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
        maxScrolls: 200,
      );
      expect(_item('Item 119'), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('the center with every type and long texts', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      var i = 0;
      for (final type in notificationTypeCases) {
        _server.add(
          id: 'n-${i++}',
          type: type.key,
          title:
              'Организатор изменил время встречи, ${type.code}: проверьте '
              'новое время и место',
          message:
              'Жаңа уақыты мен орны: Алматы қаласы, Достық даңғылы, '
              'ұзын мекенжай мәтіні, ${type.code}',
          eventTitle: 'Воскресный поход на Кок-Жайляу с ночёвкой и костром',
          targetType: type.targetType,
          requestId: type.requestId,
          decisionId: type.decisionId,
          isRead: i.isEven,
          ago: Duration(hours: i * 7),
        );
      }
      await layout.pump(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterHostPath,
      );
      expect(_items, findsWidgets);
    });

    testClientLayouts('the empty center', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterHostPath,
      );
      expect(find.byType(DsStateView), findsOneWidget);
    });
  });
}
