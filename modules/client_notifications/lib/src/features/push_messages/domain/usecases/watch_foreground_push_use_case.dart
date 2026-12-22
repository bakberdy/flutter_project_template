import 'dart:async';

import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:client_notifications/src/common/domain/push_received_signal.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Pushes received while the app is open: no system banner; each one
/// re-reads the unread count for the Notifications badge and fires the
/// [PushReceivedSignal], so an open center reloads.
@lazySingleton
class WatchForegroundPushUseCase
    implements ObservableUseCase<PushMessage, NoParams> {
  WatchForegroundPushUseCase(
    this._push,
    this._notifications,
    this._unread,
    this._received,
  );

  final PushRepository _push;
  final NotificationReadStateRepository _notifications;
  final NotificationUnreadRepository _unread;
  final PushReceivedSignal _received;

  @override
  StreamEither<PushMessage> connect(NoParams params) =>
      _push.foregroundMessages.asyncMap((message) async {
        if (message.isRight()) {
          final count = await _notifications.unreadCount();
          count.fold((_) {}, _unread.setCount);
          _received.fire();
        }
        return message;
      });

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}
}
