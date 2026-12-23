import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:client_notifications/src/common/data/models/push_message_model/push_message_model.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:client_notifications/src/common/domain/failures/push_settings_not_opened_failure.dart';
import 'package:client_notifications/src/common/domain/failures/push_unavailable_failure.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';

/// The [PushRepository] of a `gms` build: Firebase Cloud Messaging on iOS and
/// Android.
///
/// Firebase starts on the first call ([FirebasePushSetupDataSource]). Off iOS
/// and Android, or while the Firebase project is not configured, it answers as
/// `UnavailablePushRepositoryImpl` does: no permission, no token, no message.
/// A platform error is a failure and the streams never error.
@gmsServices
@LazySingleton(as: PushRepository)
class FirebasePushRepositoryImpl implements PushRepository {
  /// `messaging`, `foregroundMessages` and `openedMessages` are read only
  /// after Firebase started.
  FirebasePushRepositoryImpl(
    this._setup, {
    required this._messaging,
    required this._foregroundMessages,
    required this._openedMessages,
  });

  @factoryMethod
  factory FirebasePushRepositoryImpl.firebase(
    FirebasePushSetupDataSource setup,
  ) => FirebasePushRepositoryImpl(
    setup,
    messaging: () => FirebaseMessaging.instance,
    foregroundMessages: () => FirebaseMessaging.onMessage,
    openedMessages: () => FirebaseMessaging.onMessageOpenedApp,
  );

  static const _source = 'FirebasePushRepositoryImpl';
  static const _unavailable = PushUnavailableFailure(source: _source);
  static const _failed = UnknownFailure(source: _source);

  final FirebasePushSetupDataSource _setup;
  final FirebaseMessaging Function() _messaging;
  final Stream<RemoteMessage> Function() _foregroundMessages;
  final Stream<RemoteMessage> Function() _openedMessages;

  /// Firebase runs: on iOS or Android, once it started.
  Future<bool> _available() async =>
      ClientPlatform.name != null && await _setup.start();

  @override
  FutureEither<PushPermission> permission() =>
      _permission((messaging) => messaging.getNotificationSettings());

  @override
  FutureEither<PushPermission> requestPermission() =>
      _permission((messaging) => messaging.requestPermission());

  Future<Either<Failure, PushPermission>> _permission(
    Future<NotificationSettings> Function(FirebaseMessaging) read,
  ) async {
    if (!await _available()) return const Left(_unavailable);
    try {
      final settings = await read(_messaging());
      return Right(_permissionOf(settings.authorizationStatus));
    } on Object {
      return const Left(_failed);
    }
  }

  static PushPermission _permissionOf(AuthorizationStatus status) =>
      switch (status) {
        AuthorizationStatus.authorized => PushPermission.granted,
        AuthorizationStatus.provisional => PushPermission.provisional,
        AuthorizationStatus.denied ||
        AuthorizationStatus.deniedPermanently => PushPermission.denied,
        AuthorizationStatus.notDetermined => PushPermission.notAsked,
      };

  @override
  FutureEither<String?> token() async {
    if (!await _available()) return const Right(null);
    try {
      final messaging = _messaging();
      // On iOS the Firebase token needs the APNs token, which arrives a
      // moment after the permission; until then there is none.
      if (ClientPlatform.name == 'ios' &&
          await messaging.getAPNSToken() == null) {
        return const Right(null);
      }
      // The registration token, which every FCM backend sends to. Its
      // successor, the installation id of `register` and `onRegistered`, is
      // opt-in per app and turns this API off; switch the three token calls
      // together when the backend sends to installation ids.
      // ignore: deprecated_member_use
      return Right(await messaging.getToken());
    } on Object {
      return const Left(_failed);
    }
  }

  @override
  FutureEither<Unit> deleteToken() async {
    if (!await _available()) return const Right(unit);
    try {
      // See `token`.
      // ignore: deprecated_member_use
      await _messaging().deleteToken();
      return const Right(unit);
    } on Object {
      return const Left(_failed);
    }
  }

  @override
  StreamEither<String> get tokenRefreshes => _guarded(
    // See `token`.
    // ignore: deprecated_member_use
    () => _messaging().onTokenRefresh,
    (token) => token,
  );

  @override
  StreamEither<PushMessage> get foregroundMessages =>
      _guarded(_foregroundMessages, _messageOf);

  @override
  StreamEither<PushMessage> get openedMessages =>
      _guarded(_openedMessages, _messageOf);

  @override
  FutureEither<PushMessage?> initialMessage() async {
    if (!await _available()) return const Right(null);
    try {
      final message = await _messaging().getInitialMessage();
      return Right(message == null ? null : _messageOf(message));
    } on Object {
      return const Left(_failed);
    }
  }

  @override
  FutureEither<Unit> openSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
      return const Right(unit);
    } on Object {
      return const Left(PushSettingsNotOpenedFailure(source: _source));
    }
  }

  /// The values of [source] once Firebase runs, none otherwise; an error or
  /// a value that cannot be read becomes a failure, never a stream error.
  StreamEither<T> _guarded<S, T>(
    Stream<S> Function() source,
    T Function(S value) read,
  ) async* {
    if (!await _available()) return;
    yield* source().transform(
      StreamTransformer<S, Either<Failure, T>>.fromHandlers(
        handleData: (value, sink) {
          try {
            sink.add(Right(read(value)));
          } on Object {
            sink.add(const Left(_failed));
          }
        },
        handleError: (_, _, sink) => sink.add(const Left(_failed)),
      ),
    );
  }

  /// The push: the data values, with the title and text of its
  /// notification part when it has one.
  static PushMessage _messageOf(RemoteMessage message) =>
      PushMessageModel.fromJson({
        ...message.data,
        'title': ?message.notification?.title,
        'body': ?message.notification?.body,
      });
}
