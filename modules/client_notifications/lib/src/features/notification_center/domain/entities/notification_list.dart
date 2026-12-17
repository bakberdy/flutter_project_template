import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:equatable/equatable.dart';

/// The center's items, newest first, and whether they come from the copy on
/// the device because the network failed (BRQ-10 A9).
class NotificationList extends Equatable {
  const NotificationList({required this.items, this.fromCache = false});

  final List<AppNotification> items;
  final bool fromCache;

  @override
  List<Object?> get props => [items, fromCache];
}
