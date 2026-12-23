import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/entities/push_permission.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What the device offers for push, through a provider such as Firebase Cloud
/// Messaging. The app registers an implementation in the dependency injection;
/// `UnavailablePushRepositoryImpl` is registered until one is connected (see
/// `docs/push.md` of the module).
///
/// A repository without a provider answers every permission call with a
/// `PushUnavailableFailure` and has no token, so the app shows nothing about
/// push. A platform error is a failure, never a throw; the streams never error
/// and deliver a failure as a [Left].
abstract interface class PushRepository {
  /// The current OS permission; never opens a prompt.
  FutureEither<PushPermission> permission();

  /// Opens the OS permission dialog and returns the answer.
  FutureEither<PushPermission> requestPermission();

  /// This device's registration token, or null when none can be made.
  FutureEither<String?> token();

  /// Drops this device's token at sign-out.
  FutureEither<Unit> deleteToken();

  /// A new token after the provider rotated it.
  StreamEither<String> get tokenRefreshes;

  /// Pushes received while the app is in the foreground (no system banner).
  StreamEither<PushMessage> get foregroundMessages;

  /// Pushes the user tapped while the app was running or in the background.
  StreamEither<PushMessage> get openedMessages;

  /// The push whose tap started the app, once; null otherwise.
  FutureEither<PushMessage?> initialMessage();

  /// Opens the OS notification settings of the app.
  /// Fails with `PushSettingsNotOpenedFailure` when they did not open.
  FutureEither<Unit> openSettings();
}
