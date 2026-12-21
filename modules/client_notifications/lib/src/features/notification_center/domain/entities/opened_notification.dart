import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:equatable/equatable.dart';

/// The center after a tap on an item: the list with it read and the screen
/// it opens.
class OpenedNotification extends Equatable {
  const OpenedNotification({required this.list, this.path});

  final NotificationList list;

  /// The path of the screen to open; null when the item leads nowhere.
  final String? path;

  @override
  List<Object?> get props => [list, path];
}
