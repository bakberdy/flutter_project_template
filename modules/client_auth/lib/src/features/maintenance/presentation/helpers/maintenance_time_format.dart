import 'package:intl/intl.dart';

/// Formats the times of a maintenance window in the time zone of the device
/// and in the format of the interface language.
abstract final class MaintenanceTimeFormat {
  /// "Dec 1" (the date alone).
  static String date(DateTime instant, String locale) =>
      DateFormat.MMMd(locale).format(instant.toLocal());

  /// "8:00 PM" or "20:00", as the language writes it.
  static String time(DateTime instant, String locale) =>
      DateFormat.jm(locale).format(instant.toLocal());

  /// "Dec 1 8:00 PM".
  static String dateTime(DateTime instant, String locale) =>
      DateFormat.MMMd(locale).add_jm().format(instant.toLocal());

  /// Both instants fall on the same day of the device.
  static bool sameDay(DateTime start, DateTime end) {
    final a = start.toLocal();
    final b = end.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
