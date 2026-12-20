import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePickerMode, showCupertinoModalPopup;
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/pickers/internal/ds_cupertino_picker_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The platform pickers behind `DsPickerStyle.native`: the Cupertino wheels
/// in a sheet on iOS, the Material dialogs elsewhere. Each keeps the
/// arguments of the design system picker it stands for; what a platform
/// picker cannot show (quick times, a time zone label, the initially shown
/// month without a selection) is left out.
abstract final class DsNativePickers {
  /// Whether the native pickers of this platform are the Cupertino wheels.
  static bool get cupertino => defaultTargetPlatform == TargetPlatform.iOS;

  /// How many days around the wanted day the iOS date wheels look for one
  /// that [SelectableDayPredicate] accepts.
  static const _searchDays = 366;

  static Future<DateTime?> date(
    BuildContext context, {
    required String confirmLabel,
    required DateTime firstDate,
    required DateTime lastDate,
    required bool useRootNavigator,
    String? title,
    DateTime? initialDate,
    DateTime? initialDisplayDate,
    DateTime? currentDate,
    SelectableDayPredicate? selectableDayPredicate,
  }) async {
    final first = DateUtils.dateOnly(firstDate);
    final last = DateUtils.dateOnly(lastDate);
    if (!cupertino) {
      return showDatePicker(
        context: context,
        firstDate: first,
        lastDate: last,
        initialDate: initialDate,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        helpText: title,
        confirmText: confirmLabel,
        useRootNavigator: useRootNavigator,
      );
    }
    final day = DateUtils.dateOnly(
      initialDate ?? initialDisplayDate ?? currentDate ?? DateTime.now(),
    );
    final wanted = day.isBefore(first)
        ? first
        : day.isAfter(last)
        ? last
        : day;
    final initial = _selectable(wanted, first, last, selectableDayPredicate);
    if (initial == null) return null;
    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      useRootNavigator: useRootNavigator,
      builder: (popup) => DsCupertinoPickerSheet(
        mode: CupertinoDatePickerMode.date,
        initialValue: initial,
        minimumDate: first,
        maximumDate: last,
        selectableDayPredicate: selectableDayPredicate,
        title: title,
        confirmLabel: confirmLabel,
        cancelLabel: DesignSystemLocalizations.of(popup).pickerCancel,
      ),
    );
    return picked == null ? null : DateUtils.dateOnly(picked);
  }

  static Future<TimeOfDay?> time(
    BuildContext context, {
    required String confirmLabel,
    required int minuteStep,
    required bool useRootNavigator,
    String? title,
    TimeOfDay? initialTime,
  }) async {
    final now = TimeOfDay.now();
    final initial = _snap(initialTime ?? now, minuteStep);
    if (!cupertino) {
      final picked = await showTimePicker(
        context: context,
        initialTime: initial,
        helpText: title,
        confirmText: confirmLabel,
        useRootNavigator: useRootNavigator,
      );
      return picked == null ? null : _snap(picked, minuteStep);
    }
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      useRootNavigator: useRootNavigator,
      builder: (popup) => DsCupertinoPickerSheet(
        mode: CupertinoDatePickerMode.time,
        initialValue: today.copyWith(
          hour: initial.hour,
          minute: initial.minute,
        ),
        minuteInterval: _wheelInterval(minuteStep),
        use24hFormat: MediaQuery.alwaysUse24HourFormatOf(popup),
        title: title,
        confirmLabel: confirmLabel,
        cancelLabel: DesignSystemLocalizations.of(popup).pickerCancel,
      ),
    );
    return picked == null
        ? null
        : _snap(TimeOfDay.fromDateTime(picked), minuteStep);
  }

  /// The Material date range picker; iOS has no native one, so callers keep
  /// the design system picker there.
  static Future<DateTimeRange?> dateRange(
    BuildContext context, {
    required String applyLabel,
    required String cancelLabel,
    required DateTime firstDate,
    required DateTime lastDate,
    required bool useRootNavigator,
    String? title,
    DateTimeRange? initialRange,
    DateTime? currentDate,
    SelectableDayPredicate? selectableDayPredicate,
  }) => showDateRangePicker(
    context: context,
    firstDate: DateUtils.dateOnly(firstDate),
    lastDate: DateUtils.dateOnly(lastDate),
    initialDateRange: initialRange,
    currentDate: currentDate,
    selectableDayPredicate: selectableDayPredicate == null
        ? null
        : (day, _, _) => selectableDayPredicate(day),
    helpText: title,
    saveText: applyLabel,
    cancelText: cancelLabel,
    useRootNavigator: useRootNavigator,
  );

  /// The minute down to a multiple of [step], as the design system wheel
  /// steps it.
  static TimeOfDay _snap(TimeOfDay time, int step) => step <= 1
      ? time
      : TimeOfDay(hour: time.hour, minute: time.minute - time.minute % step);

  /// The wheel can only step by a divisor of 60; any other step is applied
  /// to the result instead.
  static int _wheelInterval(int step) =>
      step > 1 && Duration.minutesPerHour % step == 0 ? step : 1;

  /// [day] if allowed, else the nearest allowed day within the bounds, later
  /// days first; null when none is found.
  static DateTime? _selectable(
    DateTime day,
    DateTime first,
    DateTime last,
    SelectableDayPredicate? predicate,
  ) {
    if (predicate == null || predicate(day)) return day;
    for (var offset = 1; offset <= _searchDays; offset++) {
      for (final candidate in [
        DateUtils.addDaysToDate(day, offset),
        DateUtils.addDaysToDate(day, -offset),
      ]) {
        if (candidate.isBefore(first) || candidate.isAfter(last)) continue;
        if (predicate(candidate)) return candidate;
      }
    }
    return null;
  }
}
