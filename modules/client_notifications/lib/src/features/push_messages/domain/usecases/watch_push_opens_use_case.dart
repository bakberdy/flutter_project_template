import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/common/domain/usecases/push_watch_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The screens tapped pushes open: the push that started the app first, then
/// every later tap. The item is marked read and the badge follows (best
/// effort, only while signed in); a push without a target opens nothing. The
/// caller turns the target into a path and opens it through the router,
/// whose guard asks for sign-in first when the session expired.
@lazySingleton
class WatchPushOpensUseCase
    implements ObservableUseCase<NotificationTarget, PushWatchParams> {
  WatchPushOpensUseCase(
    this._push,
    this._notifications,
    this._unread,
  );

  final PushRepository _push;
  final NotificationReadStateRepository _notifications;
  final NotificationUnreadRepository _unread;

  @override
  StreamEither<NotificationTarget> connect(PushWatchParams params) {
    StreamSubscription<Object?>? subscription;
    late final StreamController<Either<Failure, PushMessage>> messages;
    // The initial push, then the later taps; a plain controller, so a
    // cancel never waits on a pending tap.
    messages = StreamController<Either<Failure, PushMessage>>(
      onListen: () {
        subscription = Stream.fromFuture(_initial()).listen(
          (initial) {
            if (initial != null) messages.add(Right(initial));
          },
          onDone: () => subscription = _push.openedMessages.listen(
            messages.add,
            onDone: messages.close,
          ),
        );
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () => subscription?.cancel(),
    );
    return messages.stream
        .asyncMap(
          (message) =>
              message.fold<Future<Either<Failure, NotificationTarget>?>>(
                (failure) async => Left(failure),
                (message) async {
                  final target = await _open(message, params.signedIn());
                  return target == null ? null : Right(target);
                },
              ),
        )
        .where((result) => result != null)
        .cast<Either<Failure, NotificationTarget>>();
  }

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}

  /// The push that opened the app; none when it cannot be read.
  Future<PushMessage?> _initial() async =>
      (await _push.initialMessage()).getOrElse(() => null);

  Future<NotificationTarget?> _open(PushMessage message, bool signedIn) async {
    final id = message.notificationId;
    if (signedIn && id != null) {
      final badge = await _notifications.markRead(id);
      badge.fold((_) {}, _unread.setCount);
    }
    return message.target;
  }
}
