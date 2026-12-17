// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'dart:async';

import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/failures/push_unavailable_failure.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The device side of push (APNs / FCM, the OS permission and the OS
/// notification settings), faked at the module's `PushGateway` contract: the
/// plugins (`firebase_messaging`, `app_settings`) are not mocked.
///
/// The OS plays its own rules:
/// - [osPermission] is the permission now; it starts as
///   [PushPermission.notAsked];
/// - "Turn on" opens the OS dialog only while the permission is not asked:
///   the dialog then answers [dialogAnswer] (granted by default). An
///   already denied permission stays denied and no dialog opens (denied for
///   good: the only way back is the OS settings, [openSettings]);
/// - [available] false reads as no push service on the build
///   ([PushUnavailableFailure]), the state of the interim gateway.
///
/// Pushes and taps arrive when a test calls [receiveInForeground],
/// [tapPush], [tapAction] or sets [launchPush]. No timers: the streams are
/// plain controllers.
class FakePushGateway implements PushGateway {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const permissionOp = 'push_gateway.permission';
  static const requestPermissionOp = 'push_gateway.request_permission';
  static const tokenOp = 'push_gateway.token';
  static const deleteTokenOp = 'push_gateway.delete_token';
  static const openSettingsOp = 'push_gateway.open_settings';

  /// The OS permission now.
  PushPermission osPermission = PushPermission.notAsked;

  /// What the OS dialog answers when it opens.
  PushPermission dialogAnswer = PushPermission.granted;

  /// False: the build has no push service.
  bool available = true;

  /// This device's FCM token; null when none can be made.
  String? tokenValue = 'fcm-token-1';

  /// The push whose tap started the app, handed out once.
  PushMessage? launchPush;

  /// How many times the OS permission dialog opened.
  int dialogsShown = 0;

  /// How many times the OS notification settings were opened.
  int settingsOpened = 0;

  /// How many times the device dropped its token.
  int tokenDeletions = 0;

  final _tokenRefreshes = StreamController<Either<Failure, String>>.broadcast();
  final _foreground =
      StreamController<Either<Failure, PushMessage>>.broadcast();
  final _opened = StreamController<Either<Failure, PushMessage>>.broadcast();
  final _actions = StreamController<Either<Failure, PushActionTap>>.broadcast();

  /// A push arrives while the app is open (no system banner).
  void receiveInForeground(PushMessage message) =>
      _foreground.add(Right(message));

  /// The user taps a push while the app runs or is in the background.
  void tapPush(PushMessage message) => _opened.add(Right(message));

  /// The user taps an inline action of a push.
  void tapAction(PushAction action, PushMessage message) =>
      _actions.add(Right(PushActionTap(action: action, message: message)));

  /// FCM rotates the token.
  void rotateToken(String token) {
    tokenValue = token;
    _tokenRefreshes.add(Right(token));
  }

  /// Closes the streams; called by the registration's teardown.
  Future<void> dispose() async {
    await _tokenRefreshes.close();
    await _foreground.close();
    await _opened.close();
    await _actions.close();
  }

  static const _source = 'FakePushGateway';

  /// Runs [op] through `FakeCallControl` (hold, count) and turns an injected
  /// failure into a [Left], as a platform error would be.
  Future<Failure?> _enter(String op) async {
    try {
      await FakeCallControl.instance.enter(op);
      return null;
    } on Exception {
      return const UnknownFailure(source: _source);
    }
  }

  @override
  FutureEither<PushPermission> permission() async {
    final failure = await _enter(permissionOp);
    if (failure != null) return Left(failure);
    if (!available) return const Left(PushUnavailableFailure(source: _source));
    return Right(osPermission);
  }

  @override
  FutureEither<PushPermission> requestPermission() async {
    final failure = await _enter(requestPermissionOp);
    if (failure != null) return Left(failure);
    if (!available) return const Left(PushUnavailableFailure(source: _source));
    if (osPermission == PushPermission.notAsked) {
      dialogsShown += 1;
      osPermission = dialogAnswer;
    }
    return Right(osPermission);
  }

  @override
  FutureEither<String?> token() async {
    final failure = await _enter(tokenOp);
    if (failure != null) return Left(failure);
    return Right(tokenValue);
  }

  @override
  FutureEither<Unit> deleteToken() async {
    final failure = await _enter(deleteTokenOp);
    if (failure != null) return Left(failure);
    tokenDeletions += 1;
    return const Right(unit);
  }

  @override
  StreamEither<String> get tokenRefreshes => _tokenRefreshes.stream;

  @override
  StreamEither<PushMessage> get foregroundMessages => _foreground.stream;

  @override
  StreamEither<PushMessage> get openedMessages => _opened.stream;

  @override
  StreamEither<PushActionTap> get actionTaps => _actions.stream;

  @override
  FutureEither<PushMessage?> initialMessage() async {
    final launch = launchPush;
    launchPush = null;
    return Right(launch);
  }

  @override
  FutureEither<Unit> openSettings() async {
    final failure = await _enter(openSettingsOp);
    if (failure != null) return Left(failure);
    settingsOpened += 1;
    return const Right(unit);
  }
}
