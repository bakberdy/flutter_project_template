import 'package:intl/intl.dart';

/// Formats the times of a maintenance window in Asia/Almaty (fixed UTC+5,
/// no daylight saving) for the interface language (Story 101.9, D6).
abstract final class MaintenanceTimeFormat {
  static const _almatyOffset = Duration(hours: 5);

  /// [utc] on the Almaty wall clock (the result is not a real UTC instant).
  static DateTime almaty(DateTime utc) => utc.toUtc().add(_almatyOffset);

  /// "1 Dec" (the date alone).
  static String date(DateTime utc, String locale) =>
      DateFormat.MMMd(locale).format(almaty(utc));

  /// "20:00".
  static String time(DateTime utc, String locale) =>
      DateFormat.Hm(locale).format(almaty(utc));

  /// "1 Dec 20:00".
  static String dateTime(DateTime utc, String locale) =>
      '${date(utc, locale)} ${time(utc, locale)}';

  /// The window starts and ends on the same Almaty day.
  static bool sameDay(DateTime startUtc, DateTime endUtc) {
    final a = almaty(startUtc);
    final b = almaty(endUtc);
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
