import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:intl/intl.dart';

/// "14:05" today, "2 Dec" earlier, in the device's time zone and the given
/// language.
String notificationTimeLabel(
  AppNotification item,
  DateTime now,
  String locale,
) {
  final local = item.createdAt.toLocal();
  return item.isFromDayOf(now)
      ? DateFormat.Hm(locale).format(local)
      : DateFormat.MMMd(locale).format(local);
}
