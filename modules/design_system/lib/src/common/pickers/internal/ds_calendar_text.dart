import 'package:design_system/src/common/pickers/internal/ds_calendar_dates.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Locale texts of the pickers, formatted with `intl` for the locale of
/// the given context (ru, kk, en; an unknown locale falls back to
/// English). Month and weekday names start with a capital letter as in
/// Figma.
class DsCalendarText {
  DsCalendarText.of(BuildContext context)
    : _locale =
          Intl.verifiedLocale(
            Localizations.localeOf(context).toString(),
            DateFormat.localeExists,
            onFailure: (_) => _fallback,
          ) ??
          _fallback;

  static const String _fallback = 'en_US';

  /// A Sunday, the start of the reference week for weekday names.
  static final DateTime _referenceSunday = DateTime(2023);

  final String _locale;

  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// "Октябрь 2026": the stand-alone month name and the year.
  String month(DateTime month) =>
      _capitalized(DateFormat('LLLL y', _locale).format(month));

  /// Short weekday names in grid order, starting on [firstDayOfWeekIndex].
  List<String> weekdays(int firstDayOfWeekIndex) => [
    for (var i = 0; i < DsCalendarDates.daysInWeek; i++)
      _capitalized(
        DateFormat.E(_locale).format(
          DsCalendarDates.addDays(
            _referenceSunday,
            (firstDayOfWeekIndex + i) % DsCalendarDates.daysInWeek,
          ),
        ),
      ),
  ];

  /// The locale's long date: "31 октября 2026 г.", "October 31, 2026".
  String date(DateTime date) => DateFormat.yMMMMd(_locale).format(date);

  /// The long date without the year: the start of a range in one year.
  String dateWithoutYear(DateTime date) =>
      DateFormat.MMMMd(_locale).format(date);

  /// What a screen reader says for a day cell: "Saturday, October 31, 2026".
  String dayLabel(DateTime date) => DateFormat.yMMMMEEEEd(_locale).format(date);

  /// "07.11.2026": the date of the masked fields, the same in every locale.
  static String numericDate(DateTime date) =>
      '${dayMonth(date.day, date.month)}$dayMonthSeparator'
      '${date.year.toString().padLeft(4, '0')}';

  /// "12.11.2026 – 18.11.2026": the period of the masked field.
  static String numericRange(DateTimeRange range) =>
      '${numericDate(range.start)}$rangeSeparator${numericDate(range.end)}';

  /// Between the two dates of a period.
  static const String rangeSeparator = ' – ';

  static final RegExp _numericDate = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$');

  /// Reads a masked "ДД.ММ.ГГГГ" text; null when it is not a day of the
  /// calendar (no 31.02).
  static DateTime? parseNumericDate(String text) {
    final match = _numericDate.firstMatch(text.trim());
    if (match == null) return null;
    final day = int.tryParse(match.group(1) ?? '');
    final month = int.tryParse(match.group(2) ?? '');
    final year = int.tryParse(match.group(3) ?? '');
    if (day == null || month == null || year == null) return null;
    final date = DateTime(year, month, day);
    // A day the month does not have rolls over to another month.
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  /// Reads a masked period; null when either date cannot be read. The
  /// order is not checked (the start can be after the end).
  static ({DateTime start, DateTime end})? parseNumericRange(String text) {
    final parts = text.split(rangeSeparator);
    if (parts.length != 2) return null;
    final start = parseNumericDate(parts[0]);
    final end = parseNumericDate(parts[1]);
    return start == null || end == null ? null : (start: start, end: end);
  }

  /// 24-hour time of the fields: "08:05".
  static String time(TimeOfDay time) =>
      '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

  static final RegExp _time = RegExp(r'^(\d{2}):(\d{2})$');

  /// Reads a masked "ЧЧ:ММ" text; null when it is not a time of day.
  static TimeOfDay? parseTime(String text) {
    final match = _time.firstMatch(text.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '');
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// "14.12": the day and the month of a masked date, the same in every
  /// locale (the year is not typed).
  static String dayMonth(int day, int month) =>
      '${_twoDigits(day)}$dayMonthSeparator${_twoDigits(month)}';

  static const String dayMonthSeparator = '.';

  static final RegExp _dayMonth = RegExp(r'^(\d{2})\.(\d{2})$');

  /// Reads a masked "ДД.ММ" text; null when it is not a day of a month
  /// (29.02 reads, 30.02 and 31.04 do not).
  static ({int day, int month})? parseDayMonth(String text) {
    final match = _dayMonth.firstMatch(text.trim());
    if (match == null) return null;
    final day = int.tryParse(match.group(1) ?? '');
    final month = int.tryParse(match.group(2) ?? '');
    if (day == null || month == null) return null;
    if (month < 1 || month > 12 || day < 1) return null;
    // 2024 is a leap year: 29.02 is a day of some year.
    if (day > DateUtils.getDaysInMonth(2024, month)) return null;
    return (day: day, month: month);
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
