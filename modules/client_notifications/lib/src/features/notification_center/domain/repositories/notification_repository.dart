import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:core/core.dart';

/// The notifications of the signed-in user.
abstract interface class NotificationRepository
    implements NotificationReadStateRepository {
  /// One page, newest first, with texts in [languageCode]. A null [cursor] is
  /// the first page.
  FutureEither<NotificationList> page({
    required String languageCode,
    String? cursor,
  });

  /// Marks one item read; returns the new badge value.
  @override
  FutureEither<int> markRead(String notificationId);

  /// Marks every item read; returns the new badge value (0).
  FutureEither<int> markAllRead();

  /// The badge value.
  @override
  FutureEither<int> unreadCount();
}
