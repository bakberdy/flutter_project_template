import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:equatable/equatable.dart';

/// The center after a tap on an item: the list with it read and where it
/// leads.
class OpenedNotification extends Equatable {
  const OpenedNotification({required this.list, this.target});

  final NotificationList list;

  /// Where the item leads; null when it leads nowhere. The app turns it into
  /// the path of a screen.
  final NotificationTarget? target;

  @override
  List<Object?> get props => [list, target];
}
