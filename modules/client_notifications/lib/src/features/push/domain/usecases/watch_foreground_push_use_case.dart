import 'dart:async';

import 'package:client_notifications/src/common/domain/push_received_signal.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Pushes received while the app is open (Story 110.2): no system banner;
/// each one re-reads the unread count for the Notifications badge and fires
/// the [PushReceivedSignal], so an open center reloads. Chat pushes are
/// counted on My events, not here (BRQ-10 R6).
@lazySingleton
class WatchForegroundPushUseCase
    implements StreamUseCase<PushMessage, NoParams> {
  WatchForegroundPushUseCase(
    this._gateway,
    this._notifications,
    this._unread,
    this._received,
  );

  final PushGateway _gateway;
  final NotificationReadState _notifications;
  final NotificationUnreadTracker _unread;
  final PushReceivedSignal _received;

  @override
  StreamEither<PushMessage> connect(NoParams params) =>
      _gateway.foregroundMessages.asyncMap((message) async {
        if (message.isRight()) {
          final count = await _notifications.unreadCount();
          count.fold((_) {}, _unread.setCount);
          _received.fire();
        }
        return message;
      });

  // The listener's cancel releases the gateway stream.
  @override
  Future<void> disconnect() async {}
}
