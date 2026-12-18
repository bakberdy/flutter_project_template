import 'dart:async';

import 'package:client_notifications/src/common/domain/contracts/notification_target_resolver.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/usecases/push_watch_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The screens tapped pushes open: the push that started the app first, then
/// every later tap. The item is marked read and the badge follows (best
/// effort, only while signed in); a push whose target is unknown to the
/// [NotificationTargetResolver] opens nothing. The caller opens the path
/// through the router, whose guard asks for sign-in first when the session
/// expired.
@lazySingleton
class WatchPushOpensUseCase implements StreamUseCase<String, PushWatchParams> {
  WatchPushOpensUseCase(
    this._gateway,
    this._notifications,
    this._unread,
    this._resolver,
  );

  final PushGateway _gateway;
  final NotificationReadState _notifications;
  final NotificationUnreadTracker _unread;
  final NotificationTargetResolver _resolver;

  @override
  StreamEither<String> connect(PushWatchParams params) {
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
          onDone: () => subscription = _gateway.openedMessages.listen(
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
          (message) => message.fold<Future<Either<Failure, String>?>>(
            (failure) async => Left(failure),
            (message) async {
              final path = await _open(message, params.signedIn());
              return path == null ? null : Right(path);
            },
          ),
        )
        .where((result) => result != null)
        .cast<Either<Failure, String>>();
  }

  // The listener's cancel releases the gateway stream.
  @override
  Future<void> disconnect() async {}

  /// The push that opened the app; none when it cannot be read.
  Future<PushMessage?> _initial() async =>
      (await _gateway.initialMessage()).getOrElse(() => null);

  Future<String?> _open(PushMessage message, bool signedIn) async {
    final id = message.notificationId;
    if (signedIn && id != null) {
      final badge = await _notifications.markRead(id);
      badge.fold((_) {}, _unread.setCount);
    }
    final target = message.target;
    return target == null ? null : _resolver.resolve(target);
  }
}
