import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Pushes received while the app is open: no system banner; each one
/// re-reads the unread count, which this stream returns for the Notifications
/// badge.
@lazySingleton
class WatchForegroundPushUseCase implements ObservableUseCase<int, NoParams> {
  const WatchForegroundPushUseCase(this._push, this._notifications);

  final PushRepository _push;
  final NotificationReadStateRepository _notifications;

  @override
  StreamEither<int> connect(NoParams params) => _push.foregroundMessages
      .where((message) => message.isRight())
      .asyncMap((_) => _notifications.unreadCount());

  // The listener's cancel releases the push stream.
  @override
  Future<void> disconnect() async {}
}
