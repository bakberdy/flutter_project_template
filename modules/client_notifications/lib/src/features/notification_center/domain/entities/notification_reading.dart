import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';

/// The list to show and the unread count read with it; null when none was
/// read.
typedef NotificationReading = ({NotificationList list, int? unread});
