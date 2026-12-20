import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:equatable/equatable.dart';

/// A page of the center's items, newest first.
class NotificationList extends Equatable {
  const NotificationList({
    required this.items,
    this.nextCursor,
    this.fromCache = false,
  });

  final List<AppNotification> items;

  /// The cursor of the next page; null when this is the last page.
  final String? nextCursor;

  /// The page is the copy kept on the device because the network failed.
  final bool fromCache;

  /// A next page can be read: there is one and the list is not the copy
  /// kept on the device.
  bool get canLoadMore => nextCursor != null && !fromCache;

  /// The items created on the day of [now], the Today group.
  List<AppNotification> today(DateTime now) =>
      items.where((item) => item.isFromDayOf(now)).toList();

  /// The items created before the day of [now], the Earlier group.
  List<AppNotification> earlier(DateTime now) =>
      items.where((item) => !item.isFromDayOf(now)).toList();

  /// Some item is unread: "Read all" has something to do.
  bool get hasUnread => items.any((item) => !item.isRead);

  /// The list with the item [id] read.
  NotificationList withRead(String id) => NotificationList(
    items: [
      for (final item in items)
        if (item.id == id) item.asRead() else item,
    ],
    nextCursor: nextCursor,
    fromCache: fromCache,
  );

  /// The list with every item read.
  NotificationList allRead() => NotificationList(
    items: [for (final item in items) item.asRead()],
    nextCursor: nextCursor,
    fromCache: fromCache,
  );

  @override
  List<Object?> get props => [items, nextCursor, fromCache];
}
