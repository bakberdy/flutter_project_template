import 'dart:async';

import 'package:client_notifications/src/common/domain/contracts/default_notification_target_resolver.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/common/domain/usecases/push_watch_params.dart';
import 'package:client_notifications/src/features/push_messages/domain/usecases/watch_push_opens_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_store.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/enable_push_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/get_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push_token/domain/repositories/push_token_repository.dart';
import 'package:client_notifications/src/features/push_token/domain/usecases/sync_push_token_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockTokens extends Mock implements PushTokenRepository {}

class _MockNotifications extends Mock implements NotificationReadState {}

class _MockGateway extends Mock implements PushGateway {}

class _MockStore extends Mock implements PushPromptStore {}

const _settingsTarget = NotificationTarget(
  type: NotificationTarget.notificationSettings,
);

PushMessage _push(String id, [NotificationTarget? target]) => PushMessage(
  notificationId: id,
  kind: NotificationKind.system,
  target: target,
);

void main() {
  late _MockGateway gateway;
  late _MockStore store;
  late _MockTokens tokens;
  // The OS permission now, and what its dialog answers.
  late PushPermission current;
  late PushPermission answer;
  late PushMessage? initial;
  late StreamController<Either<Failure, PushMessage>> taps;
  // What the prompt store holds.
  late bool explained;
  late bool dismissed;

  setUpAll(() => registerFallbackValue(PushPermission.granted));

  setUp(() {
    current = PushPermission.notAsked;
    answer = PushPermission.granted;
    initial = null;
    taps = StreamController<Either<Failure, PushMessage>>();
    // Unawaited: a stream nobody listened to never reports its close.
    addTearDown(() => unawaited(taps.close()));
    explained = false;
    dismissed = false;

    gateway = _MockGateway();
    when(gateway.permission).thenAnswer((_) async => Right(current));
    when(
      gateway.requestPermission,
    ).thenAnswer((_) async => Right(current = answer));
    when(
      gateway.token,
    ).thenAnswer((_) async => const Right('device-token-0001'));
    when(gateway.initialMessage).thenAnswer((_) async => Right(initial));
    when(() => gateway.openedMessages).thenAnswer((_) => taps.stream);
    when(
      () => gateway.tokenRefreshes,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => gateway.foregroundMessages,
    ).thenAnswer((_) => const Stream.empty());

    store = _MockStore();
    when(store.explanationShown).thenAnswer((_) async => Right(explained));
    when(store.markExplanationShown).thenAnswer((_) async {
      explained = true;
      return const Right(unit);
    });
    when(
      store.deniedBannerDismissed,
    ).thenAnswer((_) async => Right(dismissed));
    when(store.markDeniedBannerDismissed).thenAnswer((_) async {
      dismissed = true;
      return const Right(unit);
    });

    tokens = _MockTokens();
    when(
      () => tokens.register(
        token: any(named: 'token'),
        permission: any(named: 'permission'),
      ),
    ).thenAnswer((_) async => const Right(null));
  });

  group('GetPushPromptUseCase', () {
    Future<PushPrompt> prompt() => GetPushPromptUseCase(gateway, store)();

    test('explains once before the user was ever asked', () async {
      expect(await prompt(), PushPrompt.explain);
      explained = true;
      expect(await prompt(), PushPrompt.none);
    });

    test('shows the denied banner until it is closed', () async {
      current = PushPermission.denied;
      expect(await prompt(), PushPrompt.denied);
      dismissed = true;
      expect(await prompt(), PushPrompt.none);
    });

    test('shows nothing while push is allowed', () async {
      current = PushPermission.provisional;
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
      expect(await enable()(), PushPrompt.none);
      verify(gateway.requestPermission).called(1);
      expect(explained, isTrue);
      verify(
        () => tokens.register(
          token: 'device-token-0001',
          permission: PushPermission.granted,
        ),
      ).called(1);
    });

    test('a refusal still registers the device and turns to the denied '
        'banner', () async {
      answer = PushPermission.denied;

      expect(await enable()(), PushPrompt.denied);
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
      current = PushPermission.granted;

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
      initial = _push(
        'n-1',
        _settingsTarget,
      );
      final opened = <String>[];
      final subscription =
          WatchPushOpensUseCase(
                gateway,
                notifications,
                unread,
                DefaultNotificationTargetResolver(),
              )
              .connect(PushWatchParams(signedIn: () => true))
              .listen(
                (r) => r.fold((_) {}, opened.add),
              );

      taps.add(
        Right(
          _push(
            'n-2',
            _settingsTarget,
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
                DefaultNotificationTargetResolver(),
              )
              .connect(PushWatchParams(signedIn: () => false))
              .listen(
                (r) => r.fold((_) {}, opened.add),
              );

      taps
        ..add(
          Right(
            _push(
              'n-3',
              _settingsTarget,
            ),
          ),
        )
        ..add(
          const Left(UnknownFailure(source: 'test')),
        )
        ..add(
          Right(
            _push('n-4'),
          ),
        );
      await pumpEventQueue();

      expect(opened, [ClientNotificationsPaths.settings]);
      verifyNever(() => notifications.markRead(any()));
      await subscription.cancel();
    });
  });

  group('DefaultNotificationTargetResolver', () {
    final resolver = DefaultNotificationTargetResolver();

    test('the notification settings target opens the settings path', () {
      expect(
        resolver.resolve(_settingsTarget),
        ClientNotificationsPaths.settings,
      );
    });

    test('an unknown target opens nothing', () {
      expect(
        resolver.resolve(const NotificationTarget(type: 'something_else')),
        isNull,
      );
    });
  });
}
