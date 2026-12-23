import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/features/push_token/domain/push_token_domain.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// What a tapped push leads to: the screen it opens (null when it leads
/// nowhere) and the unread count read for it (null when none was read).
typedef OpenedPush = ({NotificationTarget? target, int? unread});

/// The screens tapped pushes open: the push that started the app first, then
/// every later tap. The item is marked read and the new unread count is
/// returned (best effort, only while signed in); a push without a target
/// opens nothing. The
/// caller turns the target into a path and opens it through the router,
/// whose guard asks for sign-in first when the session expired.
@lazySingleton
class WatchPushOpensUseCase
    implements ObservableUseCase<OpenedPush, PushWatchParams> {
  const WatchPushOpensUseCase(this._push, this._notifications);

  final PushRepository _push;
  final NotificationReadStateRepository _notifications;

  @override
  StreamEither<OpenedPush> connect(PushWatchParams params) {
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
    return messages.stream.asyncMap(
      (message) => message.fold<Future<Either<Failure, OpenedPush>>>(
        (failure) async => Left(failure),
        (message) async => Right(await _open(message, params.signedIn())),
      ),
    );
  }

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}

  /// The push that opened the app; none when it cannot be read.
  Future<PushMessage?> _initial() async =>
      (await _push.initialMessage()).getOrElse(() => null);

  Future<OpenedPush> _open(PushMessage message, bool signedIn) async {
    final id = message.notificationId;
    final unread = signedIn && id != null
        ? (await _notifications.markRead(id)).toOption().toNullable()
        : null;
    return (target: message.target, unread: unread);
  }
}
