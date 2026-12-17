import 'package:core/core.dart';

/// The read state of the user's notifications, shared by the center and
/// push (`notifications_mark_notification_read`,
/// `notifications_get_unread_count`).
abstract interface class NotificationReadState {
  /// Marks one item read; returns the new badge value.
  FutureEither<int> markRead(String notificationId);

  /// The badge value.
  FutureEither<int> unreadCount();
}
