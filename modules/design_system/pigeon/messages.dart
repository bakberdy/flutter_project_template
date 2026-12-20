import 'package:pigeon/pigeon.dart';

// The contract between Dart and iOS for the system date and time pickers.
// After editing it, run
//   dart run pigeon --input pigeon/messages.dart
// from modules/design_system to regenerate the Dart and Swift sides.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'design_system',
    dartOut: 'lib/src/common/pickers/internal/native/messages.g.dart',
    swiftOut: 'ios/design_system/Sources/design_system/Messages.g.swift',
  ),
)
/// A calendar day, without a time zone: the picker works on what the person
/// sees, so no instant crosses the channel.
class NativeDay {
  NativeDay({required this.year, required this.month, required this.day});

  int year;

  /// 1 to 12.
  int month;

  /// 1 to 31.
  int day;
}

/// A time of day on the 24 hour clock.
class NativeTime {
  NativeTime({required this.hour, required this.minute});

  int hour;
  int minute;
}

/// What every picker shows around its value.
class NativePickerStyle {
  NativePickerStyle({
    required this.confirmLabel,
    required this.cancelLabel,
    required this.dark,
    this.title,
    this.tint,
  });

  String confirmLabel;
  String cancelLabel;

  /// Whether the app is in its dark theme; the sheet follows it.
  bool dark;
  String? title;

  /// The accent of the app as 0xAARRGGBB, for the Done button.
  int? tint;
}

@HostApi()
abstract class NativePickersHostApi {
  /// The system date picker. Returns null when the person cancels.
  @async
  NativeDay? pickDate(
    NativePickerStyle style,
    NativeDay first,
    NativeDay last,
    NativeDay? initial,
  );

  /// The system time picker. Returns null when the person cancels.
  /// [minuteInterval] steps the minute wheel (a divisor of 60).
  @async
  NativeTime? pickTime(
    NativePickerStyle style,
    NativeTime initial,
    int minuteInterval,
    bool use24Hour,
  );
}
