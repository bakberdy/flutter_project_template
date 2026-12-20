import 'dart:async';

import 'package:flutter/services.dart';

/// The design system's haptic feedback, one call per kind of moment, so
/// every component (and product code) gives the same feel. The platform
/// decides what each feels like; where there is no haptic engine (or the
/// user turned haptics off) nothing happens.
abstract final class DsHaptics {
  /// A choice changed: a checkbox, radio, switch, chip or segment, or a
  /// picker wheel step.
  static void selection() => unawaited(HapticFeedback.selectionClick());
}
