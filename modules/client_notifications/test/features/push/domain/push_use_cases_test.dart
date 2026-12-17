import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/common/domain/rules/resolve_notification_target.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_prompt_store.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_token_repository.dart';
import 'package:client_notifications/src/features/push/domain/usecases/enable_push_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/get_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/push_watch_params.dart';
import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_actions_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_opens_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockTokens extends Mock implements PushTokenRepository {}

class _MockNotifications extends Mock implements NotificationReadState {}

class _FakeGateway implements PushGateway {
  PushPermission current = PushPermission.notAsked;
  PushPermission answer = PushPermission.granted;
  String? deviceToken = 'device-token-0001';
  PushMessage? initial;
  final opened = StreamController<Either<Failure, PushMessage>>();
  final actions = StreamController<Either<Failure, PushActionTap>>();
  int requests = 0;

  @override
  FutureEither<PushPermission> permission() async => Right(current);

  @override
  FutureEither<PushPermission> requestPermission() async {
    requests++;
    return Right(current = answer);
  }

  @override
  FutureEither<String?> token() async => Right(deviceToken);

  @override
  FutureEither<Unit> deleteToken() async {
    deviceToken = null;
    return const Right(unit);
  }

  @override
  StreamEither<String> get tokenRefreshes => const Stream.empty();

  @override
  StreamEither<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  StreamEither<PushMessage> get openedMessages => opened.stream;

  @override
  StreamEither<PushActionTap> get actionTaps => actions.stream;

  @override
  FutureEither<PushMessage?> initialMessage() async => Right(initial);

  @override
  FutureEither<Unit> openSettings() async => const Right(unit);
}

class _MemoryStore implements PushPromptStore {
  bool explained = false;
  bool dismissed = false;

  @override
  FutureEither<bool> explanationShown() async => Right(explained);

  @override
  FutureEither<Unit> markExplanationShown() async {
    explained = true;
    return const Right(unit);
  }

  @override
  FutureEither<bool> deniedBannerDismissed() async => Right(dismissed);

  @override
  FutureEither<Unit> markDeniedBannerDismissed() async {
    dismissed = true;
    return const Right(unit);
  }
}

PushMessage _push(String id, NotificationTarget target) => PushMessage(
  notificationId: id,
  type: NotificationKind.eventChanged,
  target: target,
);

void main() {
  late _FakeGateway gateway;
  late _MemoryStore store;
  late _MockTokens tokens;

  setUpAll(() => registerFallbackValue(PushPermission.granted));

  setUp(() {
    gateway = _FakeGateway();
    store = _MemoryStore();
    tokens = _MockTokens();
    when(
      () => tokens.register(
        token: any(named: 'token'),
        permission: any(named: 'permission'),
      ),
    ).thenAnswer((_) async => const Right(null));
  });

  group('GetPushPromptUseCase', () {
    Future<PushPrompt> prompt() async => (await GetPushPromptUseCase(
      gateway,
      store,
    )(const NoParams())).getOrElse(() => throw StateError('failed'));

    test('explains once before the user was ever asked', () async {
      expect(await prompt(), PushPrompt.explain);
      store.explained = true;
      expect(await prompt(), PushPrompt.none);
    });

    test('shows the denied banner until it is closed', () async {
      gateway.current = PushPermission.denied;
      expect(await prompt(), PushPrompt.denied);
      store.dismissed = true;
      expect(await prompt(), PushPrompt.none);
    });

    test('shows nothing while push is allowed', () async {
      gateway.current = PushPermission.provisional;
      expect(await prompt(), PushPrompt.none);
    });
  });

  group('EnablePushUseCase', () {
    EnablePushUseCase enable() => EnablePushUseCase(
      gateway,
      store,
      SyncPushTokenUseCase(gateway, tokens),
    );

    test('asks the OS, registers the token and shows nothing more', () async {
      final result = await enable()(const NoParams());

      expect(result, const Right<Failure, PushPrompt>(PushPrompt.none));
      expect(gateway.requests, 1);
      expect(store.explained, isTrue);
      verify(
        () => tokens.register(
          token: 'device-token-0001',
          permission: PushPermission.granted,
        ),
      ).called(1);
    });

    test('a refusal still registers the device and turns to the denied '
        'banner', () async {
      gateway.answer = PushPermission.denied;

      final result = await enable()(const NoParams());

      expect(result, const Right<Failure, PushPrompt>(PushPrompt.denied));
      verify(
        () => tokens.register(
          token: 'device-token-0001',
          permission: PushPermission.denied,
        ),
      ).called(1);
    });
  });

  group('SyncPushTokenUseCase', () {
    test('does not register a device whose user was never asked', () async {
      final result = await SyncPushTokenUseCase(
        gateway,
        tokens,
      )(const SyncPushTokenParams());

      expect(result, const Right<Failure, bool>(false));
      verifyNever(
        () => tokens.register(
          token: any(named: 'token'),
          permission: any(named: 'permission'),
        ),
      );
    });

    test('registers a rotated token with the current permission', () async {
      gateway.current = PushPermission.granted;

      final result = await SyncPushTokenUseCase(
        gateway,
        tokens,
      )(const SyncPushTokenParams(token: 'rotated-token-0002'));

      expect(result, const Right<Failure, bool>(true));
      verify(
        () => tokens.register(
          token: 'rotated-token-0002',
          permission: PushPermission.granted,
        ),
      ).called(1);
    });
  });

  group('WatchPushOpensUseCase', () {
    late _MockNotifications notifications;
    late NotificationUnreadTracker unread;

    setUp(() {
      notifications = _MockNotifications();
      unread = NotificationUnreadTracker();
      when(
        () => notifications.markRead(any()),
      ).thenAnswer((_) async => const Right(2));
    });

    test('opens the push that started the app, then later taps, marking '
        'them read', () async {
      gateway.initial = _push(
        'n-1',
        const NotificationTarget(
          type: NotificationTargetType.notificationSettings,
        ),
      );
      final opened = <String>[];
      final subscription =
          WatchPushOpensUseCase(
                gateway,
                notifications,
                unread,
              )
              .connect(PushWatchParams(signedIn: () => true))
              .listen(
                (r) => r.fold((_) {}, opened.add),
              );

      gateway.opened.add(
        Right(
          _push(
            'n-2',
            const NotificationTarget(
              type: NotificationTargetType.notificationSettings,
            ),
          ),
        ),
      );
      await pumpEventQueue();

      expect(opened, [
        ClientNotificationsPaths.settings,
        ClientNotificationsPaths.settings,
      ]);
      verify(() => notifications.markRead('n-1')).called(1);
      verify(() => notifications.markRead('n-2')).called(1);
      expect(unread.count, 2);
      await subscription.cancel();
    });

    test('a signed-out tap opens the screen without marking it read, and a '
        'push without a target opens nothing', () async {
      final opened = <String>[];
      final subscription =
          WatchPushOpensUseCase(
                gateway,
                notifications,
                unread,
              )
              .connect(PushWatchParams(signedIn: () => false))
              .listen(
                (r) => r.fold((_) {}, opened.add),
              );

      gateway.opened
        ..add(
          Right(
            _push(
              'n-3',
              const NotificationTarget(
                type: NotificationTargetType.notificationSettings,
              ),
            ),
          ),
        )
        ..add(
          const Left(UnknownFailure(source: 'test')),
        )
        ..add(
          Right(
            _push(
              'n-4',
              const NotificationTarget(type: NotificationTargetType.none),
            ),
          ),
        );
      await pumpEventQueue();

      expect(opened, [ClientNotificationsPaths.settings]);
      verifyNever(() => notifications.markRead(any()));
      await subscription.cancel();
    });
  });

  group('WatchPushActionsUseCase', () {
    const marketing = PushMessage(
      notificationId: 'n-6',
      type: NotificationKind.marketingNews,
      target: NotificationTarget(type: NotificationTargetType.none),
    );

    Future<List<String>> run(List<PushActionTap> taps) async {
      final opened = <String>[];
      final subscription =
          WatchPushActionsUseCase(
                gateway,
              )
              .connect(PushWatchParams(signedIn: () => true))
              .listen(
                (r) => r.fold((_) {}, opened.add),
              );
      for (final tap in taps) {
        gateway.actions.add(Right(tap));
      }
      await pumpEventQueue();
      await subscription.cancel();
      return opened;
    }

    test('turning marketing off opens the notification settings', () async {
      final opened = await run(const [
        PushActionTap(action: PushAction.turnOffMarketing, message: marketing),
      ]);

      expect(opened, [ClientNotificationsPaths.settings]);
    });

    test('an unknown action opens nothing', () async {
      final opened = await run(const [
        PushActionTap(action: PushAction.unknown, message: marketing),
      ]);

      expect(opened, isEmpty);
    });
  });

  group('resolveNotificationTarget', () {
    test('the notification settings target opens the settings path', () {
      expect(
        resolveNotificationTarget(
          const NotificationTarget(
            type: NotificationTargetType.notificationSettings,
          ),
        ),
        ClientNotificationsPaths.settings,
      );
    });

    test('the other targets open nothing', () {
      for (final type in [
        NotificationTargetType.settings,
        NotificationTargetType.none,
      ]) {
        expect(
          resolveNotificationTarget(NotificationTarget(type: type)),
          isNull,
        );
      }
    });
  });
}
