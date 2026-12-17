import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Enter and exit timing of the design-system overlay routes: Figma
/// `motion/duration/enter` and `exit` with the standard easing, and no
/// animation when the platform asks for reduced motion.
abstract final class DsOverlayMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static AnimationStyle style(BuildContext context) => reduced(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: DsMotion.durationEnter,
          reverseDuration: DsMotion.durationExit,
          curve: DsMotion.easingStandard,
          reverseCurve: DsMotion.easingStandard,
        );

  /// Transition duration of a `showGeneralDialog` route.
  static Duration duration(BuildContext context) =>
      reduced(context) ? DsMotion.durationReduced : DsMotion.durationEnter;

  /// Exit duration of a general route.
  static Duration exitDuration(BuildContext context) =>
      reduced(context) ? DsMotion.durationReduced : DsMotion.durationExit;
}
