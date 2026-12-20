import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePickerMode, showCupertinoModalPopup;
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/pickers/internal/ds_cupertino_picker_sheet.dart';
import 'package:design_system/src/common/pickers/internal/native/native_pickers.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The iOS date and time pickers behind `DsPickerStyle.native`: the
/// `UIDatePicker` wheels the operating system draws in a sheet (through the
/// plugin part of the design system). Where the system picker is not there
/// (the catalogue's iPhone frames on the web, tests) or cannot do the job (a
/// day predicate), the Cupertino wheels in a Flutter sheet stand in. Other
/// platforms, and the date range on every platform, use the design system
/// pickers instead. Each keeps the arguments of the design system picker it
/// stands for; what the wheels cannot show (quick times, a time zone label,
/// the initially shown month without a selection) is left out.
abstract final class DsNativePickers {
  /// Whether the operating system draws the picker: the app runs on iOS and
  /// the theme platform is the real one (the catalogue overrides it to show
  /// the iPhone look on the web).
  static bool _system(BuildContext context) =>
      NativePickers.isSupported && context.dsPlatform == defaultTargetPlatform;

  /// Whether `DsPickerStyle.native` means the iOS wheels for [context]: the
  /// theme platform is iOS. It reads the theme platform, which is the host
  /// platform unless a test or the catalogue overrides it.
  static bool appliesTo(BuildContext context) =>
      context.dsPlatform == TargetPlatform.iOS;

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
    if (_system(context) && selectableDayPredicate == null) {
      try {
        return await NativePickers.pickDate(
          firstDate: first,
          lastDate: last,
          // The wheels have no empty selection: they start on a day.
          initialDate: initialDate ?? initialDisplayDate ?? currentDate,
          title: title,
          confirmLabel: confirmLabel,
          cancelLabel: DesignSystemLocalizations.of(context).pickerCancel,
          brightness: context.dsBrightness,
          tint: context.dsColors.primary,
        );
      } on NativePickersUnavailable {
        // No system picker after all: use the Flutter wheels below.
      }
      if (!context.mounted) return null;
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
    if (_system(context)) {
      try {
        final picked = await NativePickers.pickTime(
          initialTime: (hour: initial.hour, minute: initial.minute),
          minuteInterval: _wheelInterval(minuteStep),
          use24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
          title: title,
          confirmLabel: confirmLabel,
          cancelLabel: DesignSystemLocalizations.of(context).pickerCancel,
          brightness: context.dsBrightness,
          tint: context.dsColors.primary,
        );
        return picked == null
            ? null
            : _snap(
                TimeOfDay(hour: picked.hour, minute: picked.minute),
                minuteStep,
              );
      } on NativePickersUnavailable {
        // No system picker after all: use the Flutter wheels below.
      }
      if (!context.mounted) return null;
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
