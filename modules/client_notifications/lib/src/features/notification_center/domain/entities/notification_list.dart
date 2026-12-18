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

  @override
  List<Object?> get props => [items, nextCursor, fromCache];
}
