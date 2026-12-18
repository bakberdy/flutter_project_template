import 'package:material_ui/material_ui.dart';

/// Calendar maths of the date pickers. Dates are local calendar days
/// (time of day dropped); weekday indexes count from Sunday = 0, as
/// `MaterialLocalizations.firstDayOfWeekIndex` does.
abstract final class DsCalendarDates {
  /// Weeks shown in every month grid: the most a month can touch, so the
  /// picker keeps its height when the month changes.
  static const int weeksShown = 6;

  static const int daysInWeek = DateTime.daysPerWeek;

  static DateTime day(DateTime date) => DateUtils.dateOnly(date);

  static DateTime month(DateTime date) => DateTime(date.year, date.month);

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static DateTime addMonths(DateTime month, int months) =>
      DateUtils.addMonthsToMonthDate(month, months);

  /// [date] moved by [months], its day clamped to the target month.
  static DateTime addMonthsKeepingDay(DateTime date, int months) {
    final target = addMonths(month(date), months);
    final days = DateUtils.getDaysInMonth(target.year, target.month);
    return DateTime(target.year, target.month, date.day.clamp(1, days));
  }

  static int daysIn(DateTime month) =>
      DateUtils.getDaysInMonth(month.year, month.month);

  static int monthsBetween(DateTime from, DateTime to) =>
      DateUtils.monthDelta(month(from), month(to));

  static bool sameDay(DateTime? a, DateTime? b) => DateUtils.isSameDay(a, b);

  /// The grid column of [date] for a week that starts on
  /// [firstDayOfWeekIndex].
  static int column(DateTime date, int firstDayOfWeekIndex) =>
      (date.weekday % daysInWeek - firstDayOfWeekIndex) % daysInWeek;

  /// Empty cells before the first day of [month].
  static int leadingCells(DateTime month, int firstDayOfWeekIndex) =>
      column(DateTime(month.year, month.month), firstDayOfWeekIndex);

  /// [date] clamped into [first]…[last].
  static DateTime clamp(DateTime date, DateTime first, DateTime last) {
    if (date.isBefore(first)) return first;
    if (date.isAfter(last)) return last;
    return date;
  }
}
