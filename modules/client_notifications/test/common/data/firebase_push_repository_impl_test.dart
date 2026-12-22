// The gateway uses the registration token API, which Firebase deprecated
// (see `FirebasePushRepositoryImpl.token`).
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:client_notifications/src/common/data/repositories/firebase_push_repository_impl.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/failures/push_unavailable_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSetup extends Mock implements FirebasePushSetupDataSource {}

class _MockMessaging extends Mock implements FirebaseMessaging {}

class _MockSettings extends Mock implements NotificationSettings {}

void main() {
  late _MockSetup setup;
  late _MockMessaging messaging;
  late StreamController<RemoteMessage> foreground;
  late StreamController<RemoteMessage> opened;
  late FirebasePushRepositoryImpl gateway;

  setUp(() {
    setup = _MockSetup();
    messaging = _MockMessaging();
    foreground = StreamController<RemoteMessage>.broadcast();
    opened = StreamController<RemoteMessage>.broadcast();
    when(() => setup.start()).thenAnswer((_) async => true);
    gateway = FirebasePushRepositoryImpl(
      setup,
      messaging: () => messaging,
      foregroundMessages: () => foreground.stream,
      openedMessages: () => opened.stream,
    );
  });

  tearDown(() {
    // Closed without awaiting: a stream nobody listened to never finishes
    // closing.
    unawaited(foreground.close());
    unawaited(opened.close());
    debugDefaultTargetPlatformOverride = null;
  });

  void settings(AuthorizationStatus status) {
    final answer = _MockSettings();
    when(() => answer.authorizationStatus).thenReturn(status);
    when(messaging.getNotificationSettings).thenAnswer((_) async => answer);
    when(messaging.requestPermission).thenAnswer((_) async => answer);
  }

  group('permission', () {
    for (final (status, permission) in [
      (AuthorizationStatus.authorized, PushPermission.granted),
      (AuthorizationStatus.provisional, PushPermission.provisional),
      (AuthorizationStatus.denied, PushPermission.denied),
      (AuthorizationStatus.deniedPermanently, PushPermission.denied),
      (AuthorizationStatus.notDetermined, PushPermission.notAsked),
    ]) {
      test('reads ${status.name} as ${permission.name}', () async {
        settings(status);

        expect(
          await gateway.permission(),
          Right<Failure, PushPermission>(permission),
        );
        expect(
          await gateway.requestPermission(),
          Right<Failure, PushPermission>(permission),
        );
      });
    }

    test('reads the settings without asking', () async {
      settings(AuthorizationStatus.notDetermined);

      await gateway.permission();

      verify(messaging.getNotificationSettings).called(1);
      verifyNever(messaging.requestPermission);
    });

    test('a platform error is a failure', () async {
      when(messaging.getNotificationSettings).thenThrow(Exception('channel'));

      expect(
        (await gateway.permission()).fold((f) => f, (_) => null),
        isA<UnknownFailure>(),
      );
    });

    test('Firebase starts once, on the first call', () async {
      settings(AuthorizationStatus.authorized);

      await gateway.permission();
      await gateway.permission();

      verify(() => setup.start()).called(1);
    });
  });

  group('token', () {
    test('is the registration token', () async {
      when(messaging.getToken).thenAnswer((_) async => 'fcm-token');

      expect(await gateway.token(), const Right<Failure, String?>('fcm-token'));
    });

    test('is none on iOS until the APNs token arrived', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      when(messaging.getAPNSToken).thenAnswer((_) async => null);

      expect(await gateway.token(), const Right<Failure, String?>(null));
      verifyNever(messaging.getToken);
    });

    test('a platform error is a failure', () async {
      when(messaging.getToken).thenThrow(Exception('no network'));

      expect((await gateway.token()).isLeft(), isTrue);
    });

    test('deleteToken drops it', () async {
      when(messaging.deleteToken).thenAnswer((_) async {});

      expect(await gateway.deleteToken(), const Right<Failure, Unit>(unit));
      verify(messaging.deleteToken).called(1);
    });

    test('tokenRefreshes delivers each new token', () async {
      when(() => messaging.onTokenRefresh)
          .thenAnswer((_) => Stream.fromIterable(['first', 'second']));

      expect(await gateway.tokenRefreshes.toList(), const [
        Right<Failure, String>('first'),
        Right<Failure, String>('second'),
      ]);
    });
  });

  group('messages', () {
    const pushData = {
      'notification_id': 'n-1',
      'kind': 'security',
      'target_type': NotificationTarget.notificationSettings,
    };
    const push = PushMessage(
      notificationId: 'n-1',
      kind: NotificationKind.security,
      title: 'New sign-in',
      body: 'A new device signed in',
      target: NotificationTarget(type: NotificationTarget.notificationSettings),
    );
    const remote = RemoteMessage(
      data: pushData,
      notification: RemoteNotification(
        title: 'New sign-in',
        body: 'A new device signed in',
      ),
    );

    Future<PushMessage> first(StreamEither<PushMessage> messages) async =>
        (await messages.first).getOrElse(() => throw StateError('failure'));

    test('a foreground push is read from its data and notification', () async {
      final received = first(gateway.foregroundMessages);
      await pumpEventQueue();
      foreground.add(remote);

      expect((await received).props, push.props);
    });

    test('a tapped push is an opened message', () async {
      final received = first(gateway.openedMessages);
      await pumpEventQueue();
      opened.add(remote);

      expect((await received).props, push.props);
    });

    test('a stream error is a failure, not an error', () async {
      final received = gateway.foregroundMessages.first;
      await pumpEventQueue();
      foreground.addError(Exception('decode'));

      expect((await received).isLeft(), isTrue);
    });

    test('the push that started the app is read once', () async {
      when(messaging.getInitialMessage).thenAnswer((_) async => remote);

      final initial = await gateway.initialMessage();

      expect(initial.getOrElse(() => null)?.props, push.props);
    });

    test('no push started the app', () async {
      when(messaging.getInitialMessage).thenAnswer((_) async => null);

      expect(
        await gateway.initialMessage(),
        const Right<Failure, PushMessage?>(null),
      );
    });
  });

  group('without Firebase', () {
    Future<void> expectUnavailable() async {
      expect(
        (await gateway.permission()).fold((f) => f, (_) => null),
        isA<PushUnavailableFailure>(),
      );
      expect(
        (await gateway.requestPermission()).fold((f) => f, (_) => null),
        isA<PushUnavailableFailure>(),
      );
      expect(await gateway.token(), const Right<Failure, String?>(null));
      expect(await gateway.deleteToken(), const Right<Failure, Unit>(unit));
      expect(
        await gateway.initialMessage(),
        const Right<Failure, PushMessage?>(null),
      );
      expect(await gateway.foregroundMessages.isEmpty, isTrue);
      expect(await gateway.openedMessages.isEmpty, isTrue);
      expect(await gateway.tokenRefreshes.isEmpty, isTrue);
      verifyZeroInteractions(messaging);
    }

    test('answers as the unavailable gateway off iOS and Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      await expectUnavailable();
      verifyNever(() => setup.start());
    });

    test('answers as the unavailable gateway when Firebase cannot start', () {
      when(() => setup.start()).thenAnswer((_) async => false);

      return expectUnavailable();
    });
  });
}
