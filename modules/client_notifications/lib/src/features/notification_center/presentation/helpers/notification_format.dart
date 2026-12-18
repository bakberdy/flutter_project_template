import 'package:intl/intl.dart';

/// Whether [createdAt] is on the same calendar day as [now] in the device's
/// time zone.
bool isToday(DateTime createdAt, DateTime now) {
  final a = createdAt.toLocal();
  final b = now.toLocal();
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// "14:05" today, "2 Dec" earlier, in the device's time zone and the given
/// language.
String notificationTimeLabel(DateTime createdAt, DateTime now, String locale) {
  final local = createdAt.toLocal();
  return isToday(createdAt, now)
      ? DateFormat.Hm(locale).format(local)
      : DateFormat.MMMd(locale).format(local);
}
