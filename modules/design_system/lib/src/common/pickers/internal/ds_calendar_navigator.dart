import 'package:design_system/src/common/pickers/internal/ds_calendar_dates.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The displayed month(s) and the keyboard-focused day of a date picker,
/// within [firstDate]…[lastDate]. A plain object: the picker's state calls
/// its methods inside `setState`.
class DsCalendarNavigator {
  DsCalendarNavigator({
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialFocus,
    this.selectableDayPredicate,
    this.monthsShown = 1,
  }) : firstDate = DsCalendarDates.day(firstDate),
       lastDate = DsCalendarDates.day(lastDate),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       ) {
    final start = DsCalendarDates.clamp(
      DsCalendarDates.day(initialFocus),
      this.firstDate,
      this.lastDate,
    );
    month = _firstVisibleFor(start);
    focused = _nearestEnabled(start, 1) ?? _nearestEnabled(start, -1) ?? start;
  }

  final DateTime firstDate;
  final DateTime lastDate;
  final SelectableDayPredicate? selectableDayPredicate;

  /// The most days a search for an enabled day walks, so long disabled
  /// stretches stay cheap.
  static const int _searchLimit = 366;

  /// One month (DatePicker, range One Month) or two (range Two Months).
  final int monthsShown;

  /// The first month shown.
  late DateTime month;

  /// The day that carries the keyboard focus ring.
  late DateTime focused;

  DateTime get _lastVisible =>
      DsCalendarDates.addMonths(month, monthsShown - 1);

  bool isEnabled(DateTime date) {
    final day = DsCalendarDates.day(date);
    return !day.isBefore(firstDate) &&
        !day.isAfter(lastDate) &&
        (selectableDayPredicate?.call(day) ?? true);
  }

  bool get canShowPrevious =>
      DsCalendarDates.monthsBetween(firstDate, month) > 0;

  bool get canShowNext =>
      DsCalendarDates.monthsBetween(_lastVisible, lastDate) > 0;

  /// Shows the previous (-1) or next (1) month; the focus ring keeps its
  /// day of the month where it can.
  void showMonth(int delta) {
    if (delta < 0 && !canShowPrevious || delta > 0 && !canShowNext) return;
    month = DsCalendarDates.addMonths(month, delta);
    final target = DsCalendarDates.clamp(
      DsCalendarDates.addMonthsKeepingDay(focused, delta),
      firstDate,
      lastDate,
    );
    focused =
        _nearestEnabled(target, 1) ?? _nearestEnabled(target, -1) ?? target;
    _reveal(focused);
  }

  /// Shows the same month of [year], or the nearest allowed month when
  /// that one is out of the bounds; the focus ring follows to the same day
  /// of the month where it can.
  void showYear(int year) {
    final lastDay = DateUtils.getDaysInMonth(year, focused.month);
    final target = DsCalendarDates.clamp(
      DateTime(
        year,
        focused.month,
        focused.day > lastDay ? lastDay : focused.day,
      ),
      firstDate,
      lastDate,
    );
    focused =
        _nearestEnabled(target, 1) ?? _nearestEnabled(target, -1) ?? target;
    month = _firstVisibleFor(focused);
  }

  /// Moves the focus ring for a grid key; false when [key] is not a grid
  /// key. A move onto a disabled day goes on in the same direction to the
  /// next enabled day; the ring stays when there is none.
  bool moveFocus(
    LogicalKeyboardKey key, {
    required int firstDayOfWeekIndex,
    required TextDirection textDirection,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    final column = DsCalendarDates.column(focused, firstDayOfWeekIndex);
    const week = DsCalendarDates.daysInWeek;
    final (DateTime target, int step) = switch (key) {
      LogicalKeyboardKey.arrowLeft => (
        DsCalendarDates.addDays(focused, rtl ? 1 : -1),
        rtl ? 1 : -1,
      ),
      LogicalKeyboardKey.arrowRight => (
        DsCalendarDates.addDays(focused, rtl ? -1 : 1),
        rtl ? -1 : 1,
      ),
      LogicalKeyboardKey.arrowUp => (
        DsCalendarDates.addDays(focused, -week),
        -week,
      ),
      LogicalKeyboardKey.arrowDown => (
        DsCalendarDates.addDays(focused, week),
        week,
      ),
      LogicalKeyboardKey.pageUp => (
        DsCalendarDates.addMonthsKeepingDay(focused, -1),
        -1,
      ),
      LogicalKeyboardKey.pageDown => (
        DsCalendarDates.addMonthsKeepingDay(focused, 1),
        1,
      ),
      LogicalKeyboardKey.home => (
        DsCalendarDates.addDays(focused, -column),
        1,
      ),
      LogicalKeyboardKey.end => (
        DsCalendarDates.addDays(focused, week - 1 - column),
        -1,
      ),
      _ => (focused, 0),
    };
    if (step == 0) return false;
    final found = _nearestEnabled(
      DsCalendarDates.clamp(target, firstDate, lastDate),
      step,
    );
    if (found != null) {
      focused = found;
      _reveal(found);
    }
    return true;
  }

  /// Puts the ring on [date] (a tapped day) without changing the month.
  void focus(DateTime date) => focused = DsCalendarDates.day(date);

  /// The first enabled day from [date] on, moving by [step] days, within
  /// the bounds.
  DateTime? _nearestEnabled(DateTime date, int step) {
    var candidate = date;
    for (var i = 0; i < _searchLimit; i++) {
      if (candidate.isBefore(firstDate) || candidate.isAfter(lastDate)) break;
      if (isEnabled(candidate)) return candidate;
      candidate = DsCalendarDates.addDays(candidate, step.sign);
    }
    return null;
  }

  /// Whether every day from [from] to [to] (in either order) is enabled:
  /// a period may not cross a disabled day.
  bool allEnabledBetween(DateTime from, DateTime to) {
    final start = from.isBefore(to) ? from : to;
    final end = from.isBefore(to) ? to : from;
    for (
      var day = DsCalendarDates.day(start);
      !day.isAfter(end);
      day = DsCalendarDates.addDays(day, 1)
    ) {
      if (!isEnabled(day)) return false;
    }
    return true;
  }

  /// Scrolls the months so that [date] is shown.
  void _reveal(DateTime date) {
    if (DsCalendarDates.monthsBetween(month, date) < 0) {
      month = DsCalendarDates.month(date);
    } else if (DsCalendarDates.monthsBetween(_lastVisible, date) > 0) {
      month = DsCalendarDates.addMonths(
        DsCalendarDates.month(date),
        1 - monthsShown,
      );
    }
  }

  /// The first visible month when [date] should be shown: its own month,
  /// or one earlier when the last month would pass [lastDate].
  DateTime _firstVisibleFor(DateTime date) {
    final own = DsCalendarDates.month(date);
    final overflow = DsCalendarDates.monthsBetween(
      lastDate,
      DsCalendarDates.addMonths(own, monthsShown - 1),
    );
    final shifted = overflow > 0
        ? DsCalendarDates.addMonths(own, -overflow)
        : own;
    // Never a month before firstDate, even when both bounds share a month.
    final first = DsCalendarDates.month(firstDate);
    return shifted.isBefore(first) ? first : shifted;
  }
}
