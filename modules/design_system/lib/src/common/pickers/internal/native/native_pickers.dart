/// The iOS date and time pickers, drawn by the operating system
/// (`UIDatePicker` in a sheet). The native code is the plugin part of the
/// design system (`ios/`). Everything else (Android, web, tests) throws
/// [NativePickersUnavailable], so a caller can fall back to a Flutter picker.
library;

import 'package:design_system/src/common/pickers/internal/native/messages.g.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A time of day on the 24 hour clock.
typedef NativeTimeOfDay = ({int hour, int minute});

/// Thrown when there is no system picker to show: the platform has none, or
/// the plugin is not part of the running app.
class NativePickersUnavailable implements Exception {
  const NativePickersUnavailable([this.reason = 'no system picker']);

  final String reason;

  @override
  String toString() => 'NativePickersUnavailable: $reason';
}

/// Calls the system pickers. Dates are calendar days and times are times of
/// day: no time zone crosses to the platform.
abstract final class NativePickers {
  static NativePickersHostApi _api = NativePickersHostApi();

  /// Replaces the host API in a test.
  @visibleForTesting
  // A method, not a setter: a test installs it. (No getter to pair with.)
  // ignore: use_setters_to_change_properties
  static void useHostApi(NativePickersHostApi api) => _api = api;

  /// Whether the running platform has the system pickers (iOS, not web).
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// The system date picker; null when the person cancels.
  static Future<DateTime?> pickDate({
    required DateTime firstDate,
    required DateTime lastDate,
    required String confirmLabel,
    required String cancelLabel,
    required Brightness brightness,
    DateTime? initialDate,
    String? title,
    Color? tint,
  }) async {
    final picked = await _call(
      () => _api.pickDate(
        _style(confirmLabel, cancelLabel, brightness, title, tint),
        _day(firstDate),
        _day(lastDate),
        initialDate == null ? null : _day(initialDate),
      ),
    );
    return picked == null ? null : _date(picked);
  }

  /// The system time picker; null when the person cancels.
  static Future<NativeTimeOfDay?> pickTime({
    required NativeTimeOfDay initialTime,
    required String confirmLabel,
    required String cancelLabel,
    required Brightness brightness,
    required bool use24Hour,
    int minuteInterval = 1,
    String? title,
    Color? tint,
  }) async {
    final picked = await _call(
      () => _api.pickTime(
        _style(confirmLabel, cancelLabel, brightness, title, tint),
        NativeTime(hour: initialTime.hour, minute: initialTime.minute),
        minuteInterval,
        use24Hour,
      ),
    );
    return picked == null ? null : (hour: picked.hour, minute: picked.minute);
  }

  static Future<T> _call<T>(Future<T> Function() call) async {
    if (!isSupported) throw const NativePickersUnavailable();
    try {
      return await call();
    } on MissingPluginException {
      throw const NativePickersUnavailable('plugin not registered');
    } on PlatformException catch (error) {
      // Pigeon reports a channel nobody answers as `channel-error`.
      if (error.code == 'channel-error') {
        throw const NativePickersUnavailable('plugin not registered');
      }
      rethrow;
    }
  }

  static NativePickerStyle _style(
    String confirmLabel,
    String cancelLabel,
    Brightness brightness,
    String? title,
    Color? tint,
  ) => NativePickerStyle(
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    dark: brightness == Brightness.dark,
    title: title,
    tint: tint?.toARGB32(),
  );

  static NativeDay _day(DateTime date) =>
      NativeDay(year: date.year, month: date.month, day: date.day);

  static DateTime _date(NativeDay day) =>
      DateTime(day.year, day.month, day.day);
}
