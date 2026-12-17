import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:core/core.dart';

/// The `notifications_*` operations of the center (BRQ-10 S3).
abstract interface class NotificationRepository
    implements NotificationReadState {
  /// `notifications_list_notifications`: every item of the last 30 days,
  /// newest first (all pages).
  FutureEither<List<AppNotification>> list();

  /// `notifications_mark_notification_read`: returns the new badge value.
  @override
  FutureEither<int> markRead(String notificationId);

  /// `notifications_mark_all_read`: returns the new badge value (0).
  FutureEither<int> markAllRead();

  /// `notifications_get_unread_count`.
  @override
  FutureEither<int> unreadCount();
}
