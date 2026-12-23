import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:equatable/equatable.dart';

/// The center after a tap on an item: the list with it read, where it leads
/// and the unread count left.
class OpenedNotification extends Equatable {
  const OpenedNotification({required this.list, this.target, this.unread});

  final NotificationList list;

  /// Where the item leads; null when it leads nowhere. The app turns it into
  /// the path of a screen.
  final NotificationTarget? target;

  /// Null when no count was read.
  final int? unread;

  @override
  List<Object?> get props => [list, target, unread];
}
