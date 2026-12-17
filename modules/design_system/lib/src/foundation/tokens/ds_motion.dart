import 'package:flutter/animation.dart';

/// Layer 2. Figma collection `Behavior`, `motion/*`.
abstract final class DsMotion {
  static const Duration durationShort = Duration(milliseconds: 100);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationLong = Duration(milliseconds: 500);
  static const Duration durationEnter = Duration(milliseconds: 300);
  static const Duration durationExit = Duration(milliseconds: 200);
  static const Duration durationHover = Duration(milliseconds: 100);
  static const Duration durationPressed = Duration(milliseconds: 100);

  /// Used instead of every other duration when the user asks for reduced
  /// motion.
  static const Duration durationReduced = Duration.zero;

  static const Cubic easingStandard = Cubic(0.2, 0, 0, 1);
  static const Cubic easingEmphasized = Cubic(0.05, 0.7, 0.1, 1);
  static const Cubic easingEnter = Cubic(0, 0, 0, 1);
  static const Cubic easingExit = Cubic(0.3, 0, 1, 1);

  /// Time a snackbar stays without an action and with one
  /// (`Mobile/Snackbar`, `Desktop/Snackbar`).
  static const Duration snackbarDuration = Duration(seconds: 4);
  static const Duration snackbarDurationWithAction = Duration(seconds: 6);

  /// One cycle of an indeterminate progress indicator and of the skeleton
  /// shimmer. Figma has no value (the motion is runtime only).
  static const Duration durationLoop = Duration(milliseconds: 1500);

  /// `Desktop/Tooltip`: delay before it shows on hover, and how long it
  /// stays after a long press. Figma has no value (runtime only).
  static const Duration tooltipWait = durationLong;
  static const Duration tooltipDisplay = Duration(milliseconds: 1500);
}
