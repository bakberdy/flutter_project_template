// BRQ-10 S1, S2 step 3, S4, A1, A12, AC3, AC4, AC13 and Stories 110.2 and
// 110.3 on the real push prompt banner (above the center list), the real
// `PushHost`, bloc, use cases and repositories. Faked: the remote data
// sources and, at the module's `PushGateway` contract, the OS and the push
// service (the plugins are not mocked).
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/notification_center_host.dart';
import '../../../support/notification_type_cases.dart';

late ClientNotificationsLocalizations _en;

Future<ClientNotificationsLocalizations> _l10n(String language) =>
    ClientNotificationsLocalizations.delegate.load(Locale(language));

FakePushGateway get _os => sl<FakePushGateway>();
FakePushTokenRemoteDataSource get _tokens =>
    sl<FakePushTokenRemoteDataSource>();
FakeNotificationRemoteDataSource get _server =>
    sl<FakeNotificationRemoteDataSource>();

Finder _banner() => find.byType(DsBanner);

Finder _bannerButton(String label) => find.descendant(
  of: _banner(),
  matching: find.widgetWithText(DsButton, label),
);

Finder _bannerClose() =>
    find.descendant(of: _banner(), matching: find.byType(DsIconButton));

PushMessage _push(
  NotificationTypeCase type, {
  String id = 'n-1',
  List<String> actions = const [],
}) => PushMessage(
  notificationId: id,
  type: NotificationKind.fromKey(type.key),
  title: 'Title',
  body: 'Body',
  actions: actions,
  target: NotificationTarget(
    type: NotificationTargetType.fromKey(type.targetType),
    eventId: 'e-1',
    requestId: type.requestId,
    decisionId: type.decisionId,
  ),
);

PushMessage _eventPush({String id = 'n-1', String type = 'reminder_24h'}) =>
    PushMessage(
      notificationId: id,
      type: NotificationKind.fromKey(type),
      target: const NotificationTarget(
        type: NotificationTargetType.event,
        eventId: 'e-1',
      ),
    );

/// What the screen under test hands back besides the shell.
class _Hosted {
  _Hosted(this.env, this.shell, this.signedIn, this.opened);

  final ClientFakeEnvironment env;

  final ClientTestRouter shell;

  /// The sign-in state the push host sees; set it to sign in or out.
  final ValueNotifier<bool> signedIn;

  /// Every path the push host asked the shell to open.
  final List<String> opened;
}

void main() {
  setUpAll(() async => _en = await _l10n('en'));

  /// The center with the push banner above its list.
  Future<ClientTestRouter> startCenter(
    WidgetTester tester, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    Locale locale = const Locale('en'),
    void Function()? setUp,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    setUp?.call();
    return pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterWithPushHostPath,
      locale: locale,
    );
  }

  /// The center under a `PushHost`, the way the app places it.
  Future<_Hosted> startHosted(
    WidgetTester tester, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    void Function()? setUp,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    setUp?.call();
    final signedIn = ValueNotifier<bool>(viewer.isSignedIn);
    addTearDown(signedIn.dispose);
    final opened = <String>[];
    final shell = await pumpClientRoutes(
      tester,
      routes: notificationCenterHostRoutes,
      path: notificationCenterHostPath,
      wrap: (app) => ValueListenableBuilder<bool>(
        valueListenable: signedIn,
        builder: (_, value, _) =>
            PushHost(signedIn: value, onOpen: opened.add, child: app),
      ),
    );
    return _Hosted(env, shell, signedIn, opened);
  }

  group('what the center says about push (S1 step 3, A1)', () {
    final matrix = <ShownWhen<PushPermission>>[
      ShownWhen(
        'the explanation before the OS dialog',
        brq: 'BRQ-10 S1 step 3 (never asked); Story 110.2 D2',
        when: {PushPermission.notAsked},
        finder: () => find.text(_en.pushExplainTitle),
      ),
      ShownWhen(
        'the "Turn on" and "Not now" actions',
        brq: 'BRQ-10 S1 step 3; Story 110.2 D2',
        when: {PushPermission.notAsked},
        finder: () => find.widgetWithText(DsButton, _en.pushExplainEnable),
      ),
      ShownWhen(
        'the denied banner',
        brq: 'BRQ-10 A1 (one banner explains how to enable push)',
        when: {PushPermission.denied},
        finder: () => find.text(_en.pushDeniedTitle),
      ),
      ShownWhen(
        'the way to the system settings',
        brq: 'BRQ-10 A1; Story 110.2 D3',
        when: {PushPermission.denied},
        finder: () => find.widgetWithText(DsButton, _en.pushDeniedOpenSettings),
      ),
      const ShownWhen(
        'any banner at all',
        brq: 'BRQ-10 A1 (granted: nothing to explain)',
        when: {PushPermission.notAsked, PushPermission.denied},
        finder: _banner,
      ),
    ];

    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final permission in PushPermission.values) {
        testWidgets(
          'OS permission ${permission.name} in ${locale.languageCode}',
          (
            tester,
          ) async {
            await startCenter(
              tester,
              locale: locale,
              setUp: () => _os.osPermission = permission,
            );
            // The matrix texts are English; the banner count holds in ru too.
            if (locale.languageCode == 'en') {
              expectShownWhen(matrix, permission);
            } else {
              expect(
                _banner().evaluate().length,
                {
                      PushPermission.notAsked,
                      PushPermission.denied,
                    }.contains(permission)
                    ? 1
                    : 0,
              );
            }
          },
        );
      }
    }

    testWidgets('a build without a push service shows no banner', (
      tester,
    ) async {
      await startCenter(tester, setUp: () => _os.available = false);
      expect(_banner(), findsNothing);
    });

    testWidgets('items reach the center whatever the permission (AC4)', (
      tester,
    ) async {
      await startCenter(
        tester,
        setUp: () {
          _os.osPermission = PushPermission.denied;
          _server.add(title: 'Changed time');
        },
      );
      expect(find.text('Changed time'), findsOneWidget);
      expect(_banner(), findsOneWidget);
    });

    testWidgets('the explanation is in Russian and Kazakh too', (tester) async {
      for (final language in const ['ru', 'kk']) {
        final l10n = await _l10n(language);
        await startCenter(tester, locale: Locale(language));
        expect(find.text(l10n.pushExplainTitle), findsOneWidget);
        expect(find.text(l10n.pushExplainEnable), findsOneWidget);
      }
    });
  });

  group('turn on', () {
    testWidgets('granted: one OS dialog, the token registered, banner gone', (
      tester,
    ) async {
      await startCenter(tester);
      await tester.tap(_bannerButton(_en.pushExplainEnable));
      await settleClient(tester);
      expect(_os.dialogsShown, 1);
      expect(_banner(), findsNothing);
      expect(_tokens.registrations, hasLength(1));
      expect(
        _tokens.registrations.single,
        containsPair('token', 'fcm-token-1'),
      );
      expect(
        _tokens.registrations.single,
        containsPair('permission', 'granted'),
      );
      expect(_tokens.registrations.single['platform'], 'android');
    });

    testWidgets(
      'denied: the token is still registered, the denied banner follows',
      (
        tester,
      ) async {
        await startCenter(
          tester,
          setUp: () => _os.dialogAnswer = PushPermission.denied,
        );
        await tester.tap(_bannerButton(_en.pushExplainEnable));
        await settleClient(tester);
        expect(_os.dialogsShown, 1);
        expect(
          _tokens.registrations.single,
          containsPair('permission', 'denied'),
        );
        expect(find.text(_en.pushDeniedTitle), findsOneWidget);
        expect(find.text(_en.pushExplainTitle), findsNothing);
      },
    );

    testWidgets('no token is registered before the user is asked', (
      tester,
    ) async {
      await startCenter(tester);
      expect(_tokens.registrations, isEmpty);
      expect(
        FakeCallControl.instance.calls(
          FakePushTokenRemoteDataSource.registerOp,
        ),
        0,
      );
    });

    testWidgets('"Not now": nothing is asked or sent and it never comes back', (
      tester,
    ) async {
      await startCenter(tester);
      await tester.tap(_bannerButton(_en.pushExplainLater));
      await settleClient(tester);
      expect(_banner(), findsNothing);
      expect(_os.dialogsShown, 0);
      expect(_tokens.registrations, isEmpty);
      await pumpClientRoutes(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterWithPushHostPath,
      );
      expect(_banner(), findsNothing, reason: 'no repeated prompt (A1)');
    });

    testWidgets('"Turn on" loads on its own button and succeeds', (
      tester,
    ) async {
      await startCenter(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _bannerButton(_en.pushExplainEnable),
        operation: FakePushGateway.requestPermissionOp,
      );
    });

    testWidgets('"Turn on" loads on its own button and fails', (tester) async {
      await startCenter(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _bannerButton(_en.pushExplainEnable),
        operation: FakePushGateway.requestPermissionOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_tokens.registrations, isEmpty);
    });

    testWidgets('"Not now" is off while "Turn on" waits for the OS', (
      tester,
    ) async {
      await startCenter(tester);
      FakeCallControl.instance.hold(FakePushGateway.requestPermissionOp);
      await tester.tap(_bannerButton(_en.pushExplainEnable));
      await tester.pump();
      final later = tester.widget<DsButton>(
        _bannerButton(_en.pushExplainLater),
      );
      expect(later.onPressed, isNull);
      FakeCallControl.instance.release(FakePushGateway.requestPermissionOp);
      await settleClient(tester);
    });
  });

  group('denied for good: the way to the system settings (A1)', () {
    void denied() => _os.osPermission = PushPermission.denied;

    testWidgets('the OS dialog never opens again', (tester) async {
      await startCenter(tester, setUp: denied);
      expect(find.text(_en.pushExplainTitle), findsNothing);
      expect(_os.dialogsShown, 0);
      expect(
        FakeCallControl.instance.calls(FakePushGateway.requestPermissionOp),
        0,
      );
    });

    testWidgets('"Open settings" opens the OS settings', (tester) async {
      await startCenter(tester, setUp: denied);
      await tester.tap(_bannerButton(_en.pushDeniedOpenSettings));
      await settleClient(tester);
      expect(_os.settingsOpened, 1);
      expect(find.text(_en.pushDeniedTitle), findsOneWidget);
    });

    testWidgets('back from the settings with push on: the banner goes', (
      tester,
    ) async {
      await startCenter(tester, setUp: denied);
      _os.osPermission = PushPermission.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settleClient(tester);
      expect(_banner(), findsNothing);
    });

    testWidgets(
      'back from the settings with push still off: the banner stays',
      (
        tester,
      ) async {
        await startCenter(tester, setUp: denied);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await settleClient(tester);
        expect(find.text(_en.pushDeniedTitle), findsOneWidget);
      },
    );

    testWidgets('closing the banner removes it for good', (tester) async {
      await startCenter(tester, setUp: denied);
      await tester.tap(_bannerClose());
      await settleClient(tester);
      expect(_banner(), findsNothing);
      await pumpClientRoutes(
        tester,
        routes: notificationCenterHostRoutes,
        path: notificationCenterWithPushHostPath,
      );
      expect(_banner(), findsNothing, reason: 'no repeated prompt (A1)');
    });

    testWidgets('"Open settings" loads on its own button and succeeds', (
      tester,
    ) async {
      await startCenter(tester, setUp: denied);
      await expectActionLoadsOnItsButton(
        tester,
        button: _bannerButton(_en.pushDeniedOpenSettings),
        operation: FakePushGateway.openSettingsOp,
      );
    });

    testWidgets('"Open settings" loads on its own button and fails', (
      tester,
    ) async {
      await startCenter(tester, setUp: denied);
      await expectActionLoadsOnItsButton(
        tester,
        button: _bannerButton(_en.pushDeniedOpenSettings),
        operation: FakePushGateway.openSettingsOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_os.settingsOpened, 0);
    });
  });

  group('token registration (S1, 4.7)', () {
    for (final permission in [
      PushPermission.granted,
      PushPermission.provisional,
      PushPermission.denied,
    ]) {
      testWidgets(
        'signed in with ${permission.name}: registered at launch with it',
        (tester) async {
          await startHosted(tester, setUp: () => _os.osPermission = permission);
          expect(_tokens.registrations, hasLength(1));
          expect(
            _tokens.registrations.single,
            containsPair('permission', permission.contractKey),
          );
          expect(_tokens.registrations.single['token'], 'fcm-token-1');
        },
      );
    }

    testWidgets('never asked: nothing is registered at launch', (tester) async {
      await startHosted(tester);
      expect(_tokens.registrations, isEmpty);
    });

    testWidgets('a guest registers nothing', (tester) async {
      await startHosted(
        tester,
        viewer: ClientViewer.guest,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      expect(_tokens.registrations, isEmpty);
    });

    testWidgets('signing in registers the token', (tester) async {
      final hosted = await startHosted(
        tester,
        viewer: ClientViewer.guest,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      expect(_tokens.registrations, isEmpty);
      await hosted.env.setViewer(const ClientViewer.signedIn());
      hosted.signedIn.value = true;
      await settleClient(tester);
      expect(_tokens.registrations, hasLength(1));
    });

    testWidgets('a rotated token is registered while signed in', (
      tester,
    ) async {
      await startHosted(
        tester,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      _os.rotateToken('fcm-token-2');
      await settleClient(tester);
      expect(_tokens.registrations.map((r) => r['token']), [
        'fcm-token-1',
        'fcm-token-2',
      ]);
    });

    testWidgets('a rotated token is not sent while signed out', (tester) async {
      await startHosted(
        tester,
        viewer: ClientViewer.guest,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      _os.rotateToken('fcm-token-2');
      await settleClient(tester);
      expect(_tokens.registrations, isEmpty);
    });

    testWidgets('the token goes with the device language (R5): en', (
      tester,
    ) async {
      await startHosted(
        tester,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      expect(_tokens.registrations.single['language'], 'en');
    });

    for (final language in const ['ru', 'kk']) {
      testWidgets('the token goes with the device language (R5): $language', (
        tester,
      ) async {
        await startHosted(
          tester,
          setUp: () {
            _os.osPermission = PushPermission.granted;
            sl<FakeDeviceLocaleReader>().language = language;
          },
        );
        expect(_tokens.registrations.single['language'], language);
      });
    }

    testWidgets('a language the app has no texts in falls back to ru', (
      tester,
    ) async {
      await startHosted(
        tester,
        setUp: () {
          _os.osPermission = PushPermission.granted;
          sl<FakeDeviceLocaleReader>().language = 'fr';
        },
      );
      expect(_tokens.registrations.single['language'], 'ru');
    });

    testWidgets('sign-out removes the token while the session is valid', (
      tester,
    ) async {
      await startHosted(
        tester,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      expect(_tokens.registeredToken, 'fcm-token-1');
      final done = sl<SignOutHooks>().run();
      await settleClient(tester);
      await done;
      expect(_tokens.registeredToken, isNull);
      expect(_os.tokenDeletions, 1);
    });

    testWidgets('a failing token removal does not block sign-out', (
      tester,
    ) async {
      await startHosted(
        tester,
        setUp: () => _os.osPermission = PushPermission.granted,
      );
      FakeCallControl.instance.failNext(FakePushTokenRemoteDataSource.deleteOp);
      final done = sl<SignOutHooks>().run();
      await settleClient(tester);
      await done;
    });
  });

  group('what a tapped push opens (S1 step 4)', () {
    for (final type in notificationTypeCases) {
      testWidgets(
        '${type.code} ${type.key}: ${type.opens ?? 'nothing'} (${type.brq})',
        (
          tester,
        ) async {
          final hosted = await startHosted(
            tester,
            setUp: () => _server.add(id: 'n-1', type: type.key),
          );
          _os.tapPush(_push(type));
          await settleClient(tester);
          expect(hosted.opened, [?type.opens]);
          expect(_server.markedRead, [
            'n-1',
          ], reason: 'a tap on a push marks it read');
        },
      );
    }

    testWidgets(
      'an expired session: the path is handed over, nothing is read (FR-008)',
      (
        tester,
      ) async {
        final hosted = await startHosted(
          tester,
          viewer: ClientViewer.guest,
          setUp: () => _server.add(id: 'n-1'),
        );
        _os.tapPush(_eventPush());
        await settleClient(tester);
        expect(hosted.opened, [ClientEventsPaths.eventPageOf('e-1')]);
        expect(
          FakeCallControl.instance.calls(
            FakeNotificationRemoteDataSource.markReadOp,
          ),
          0,
        );
      },
    );

    testWidgets('a push without a target opens nothing', (tester) async {
      final hosted = await startHosted(tester);
      _os.tapPush(
        const PushMessage(
          notificationId: 'n-1',
          type: NotificationKind.unknown,
          target: NotificationTarget(type: NotificationTargetType.none),
        ),
      );
      await settleClient(tester);
      expect(hosted.opened, isEmpty);
    });

    testWidgets('the push that started the app opens once', (tester) async {
      final hosted = await startHosted(
        tester,
        setUp: () {
          _server.add(id: 'n-1');
          _os.launchPush = _eventPush();
        },
      );
      await settleClient(tester);
      expect(hosted.opened, [ClientEventsPaths.eventPageOf('e-1')]);
    });
  });

  group('a push received while the app is open', () {
    testWidgets('no screen opens, the badge follows and the center reloads', (
      tester,
    ) async {
      final hosted = await startHosted(
        tester,
        setUp: () => _server.add(id: 'a', title: 'First'),
      );
      expect(sl<NotificationUnreadTracker>().count, 1);
      _server.add(
        id: 'b',
        title: 'Arrived by push',
        ago: const Duration(minutes: -1),
      );
      _os.receiveInForeground(_eventPush(id: 'b', type: 'event_changed'));
      await settleClient(tester);
      expect(hosted.opened, isEmpty);
      expect(sl<NotificationUnreadTracker>().count, 2);
      expect(find.text('Arrived by push'), findsOneWidget);
    });

    testWidgets('a chat push does not raise the Notifications badge (R6)', (
      tester,
    ) async {
      await startHosted(tester, setUp: () => _server.add(id: 'a'));
      _server.add(id: 'chat', type: 'chat_message', targetType: 'chat');
      _os.receiveInForeground(_eventPush(id: 'chat', type: 'chat_message'));
      await settleClient(tester);
      expect(sl<NotificationUnreadTracker>().count, 1);
    });
  });

  group('inline actions and reminders (S4, AC3, AC13)', () {
    void seedGoing({bool going = true}) {
      final world = sl<FakeEventWorld>();
      world.seedEvent(
        startAt: world.now().add(const Duration(hours: 20)),
        relation: going ? FakeEventRelation.going : FakeEventRelation.none,
      );
      _server.add(id: 'n-1', type: 'reminder_24h');
    }

    final confirm = _eventPush();

    testWidgets(
      'N6 "I\'m coming": recorded, marked read, nothing opens (AC3)',
      (
        tester,
      ) async {
        final hosted = await startHosted(tester, setUp: seedGoing);
        _os.tapAction(PushAction.confirmAttendance, confirm);
        await settleClient(tester);
        expect(
          FakeCallControl.instance.calls(
            FakeParticipationRemoteDataSource.confirmAttendanceOp,
          ),
          1,
        );
        expect(sl<FakeEventWorld>().event('e-1')?.confirmed, isTrue);
        expect(_server.markedRead, ['n-1']);
        expect(hosted.opened, isEmpty);
      },
    );

    testWidgets('N6 "I\'m coming" refused: the event page opens', (
      tester,
    ) async {
      final hosted = await startHosted(
        tester,
        setUp: () => seedGoing(going: false),
      );
      _os.tapAction(PushAction.confirmAttendance, confirm);
      await settleClient(tester);
      expect(hosted.opened, [ClientEventsPaths.eventPageOf('e-1')]);
      expect(_server.markedRead, isEmpty);
    });

    testWidgets('N6 "I\'m coming" with an expired session: the event page', (
      tester,
    ) async {
      final hosted = await startHosted(
        tester,
        viewer: ClientViewer.guest,
        setUp: seedGoing,
      );
      _os.tapAction(PushAction.confirmAttendance, confirm);
      await settleClient(tester);
      expect(hosted.opened, [ClientEventsPaths.eventPageOf('e-1')]);
      expect(
        FakeCallControl.instance.calls(
          FakeParticipationRemoteDataSource.confirmAttendanceOp,
        ),
        0,
      );
    });

    testWidgets(
      '"Turn off" on a marketing push opens the settings (S2 step 3)',
      (
        tester,
      ) async {
        final hosted = await startHosted(tester);
        _os.tapAction(
          PushAction.turnOffMarketing,
          const PushMessage(
            notificationId: 'm-1',
            type: NotificationKind.marketingRecommendation,
            target: NotificationTarget(
              type: NotificationTargetType.notificationSettings,
            ),
          ),
        );
        await settleClient(tester);
        expect(hosted.opened, [ClientNotificationsPaths.settings]);
      },
    );

    testWidgets('an unknown action does nothing', (tester) async {
      final hosted = await startHosted(tester);
      _os.tapAction(PushAction.unknown, confirm);
      await settleClient(tester);
      expect(hosted.opened, isEmpty);
    });
  });

  group('layout', () {
    for (final permission in [PushPermission.notAsked, PushPermission.denied]) {
      testClientLayouts('the ${permission.name} banner above the list', (
        tester,
        layout,
      ) async {
        final env = await ClientFakeEnvironment.create(
          viewer: const ClientViewer.signedIn(),
        );
        addTearDown(env.dispose);
        _os.osPermission = permission;
        _server.add(
          title: 'Организатор изменил время встречи: проверьте новое время',
          eventTitle: 'Воскресный поход на Кок-Жайляу с ночёвкой и костром',
        );
        await layout.pump(
          tester,
          routes: notificationCenterHostRoutes,
          path: notificationCenterWithPushHostPath,
        );
        expect(_banner(), findsOneWidget);
      });
    }
  });
}
