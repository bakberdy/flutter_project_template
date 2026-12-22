import 'package:core/core.dart';

/// The read state of the user's notifications, shared by the center and push.
abstract interface class NotificationReadStateRepository {
  /// Marks one item read; returns the new badge value.
  FutureEither<int> markRead(String notificationId);

  /// The badge value.
  FutureEither<int> unreadCount();
}
