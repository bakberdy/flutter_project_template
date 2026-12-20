import 'package:client_notifications/src/features/notification_center/data/models/notification_page_model/notification_page_model.dart';

/// The notifications of the signed-in user.
///
/// An app connects its backend by implementing this interface and registering
/// the implementation in its dependency injection. Every method throws an
/// `ApiException` of `core` for an expected failure (no connection, timeout, an
/// error answer); the repository maps it to a `Failure`. The unread count that
/// mark methods return is the count after the change.
abstract interface class NotificationDataSource {
  /// One page of notifications, newest first, with texts in [languageCode]
  /// (`ru`, `kk` or `en`). [cursor] is null for the first page, otherwise the
  /// `nextCursor` of the previous page. At most [limit] items are returned.
  Future<NotificationPageModel> list({
    required String languageCode,
    required int limit,
    String? cursor,
  });

  /// Marks one notification read and returns the unread count.
  ///
  /// Throws an error answer with the status 404 when it does not exist.
  Future<int> markRead(String notificationId);

  /// Marks every notification read and returns the unread count (0).
  Future<int> markAllRead();

  /// The number of unread notifications.
  Future<int> unreadCount();
}
