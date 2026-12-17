import 'package:intl/intl.dart';

/// Kazakhstan time (UTC+5), the zone the center groups by (BRQ-10 S3).
DateTime almatyTime(DateTime utc) => utc.toUtc().add(const Duration(hours: 5));

/// Whether [createdAt] is on the same Almaty calendar day as [now].
bool isToday(DateTime createdAt, DateTime now) {
  final a = almatyTime(createdAt);
  final b = almatyTime(now);
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// "14:05" today, "2 Dec" earlier.
String notificationTimeLabel(DateTime createdAt, DateTime now, String locale) {
  final local = almatyTime(createdAt);
  return isToday(createdAt, now)
      ? DateFormat.Hm(locale).format(local)
      : DateFormat.MMMd(locale).format(local);
}
