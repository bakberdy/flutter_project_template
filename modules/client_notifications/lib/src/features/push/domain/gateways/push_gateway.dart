import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What the device offers for push (APNs / FCM). Until the FCM adapter and
/// the Firebase apps are configured (config-todos M6; Story 110.2 D1) the app
/// registers `UnavailablePushGateway`, which reports push as unavailable.
/// A platform error is a failure, never a throw; the streams never error
/// and deliver a failure as a [Left].
abstract interface class PushGateway {
  /// The current OS permission; never opens a prompt.
  FutureEither<PushPermission> permission();

  /// Opens the OS permission dialog and returns the answer.
  FutureEither<PushPermission> requestPermission();

  /// This device's FCM registration token, or null when none can be made.
  FutureEither<String?> token();

  /// Drops this device's token at sign-out.
  FutureEither<Unit> deleteToken();

  /// A new token after FCM rotated it.
  StreamEither<String> get tokenRefreshes;

  /// Pushes received while the app is in the foreground (no system banner).
  StreamEither<PushMessage> get foregroundMessages;

  /// Pushes the user tapped while the app was running or in the background.
  StreamEither<PushMessage> get openedMessages;

  /// Inline actions tapped on a push (N6 "I'm coming"), delivered to the
  /// app without opening a screen.
  StreamEither<PushActionTap> get actionTaps;

  /// The push whose tap started the app, once; null otherwise.
  FutureEither<PushMessage?> initialMessage();

  /// Opens the OS notification settings of the app.
  FutureEither<Unit> openSettings();
}
