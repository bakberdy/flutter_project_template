import 'dart:math' as math;

import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Where the snackbar sits in the width the `Scaffold` gives it, worked out
/// from that width alone so it follows every resize: 16 from the sides and
/// the bottom, 280–720 wide and centred, never wider than the room left by
/// the margins.
@immutable
class DsSnackbarLayout {
  factory DsSnackbarLayout.of(double slotWidth) {
    const margin = DsSpacing.spacing16;
    final room = math.max<double>(0, slotWidth - 2 * margin);
    final width = room
        .clamp(
          math.min(DsSize.snackbarMinWidth, room),
          math.min(DsSize.snackbarMaxWidth, room),
        )
        .toDouble();
    return DsSnackbarLayout._(
      start: (slotWidth - width) / 2,
      width: width,
      bottom: margin,
    );
  }

  const DsSnackbarLayout._({
    required this.start,
    required this.width,
    required this.bottom,
  });

  /// Distance from the leading edge of the slot.
  final double start;
  final double width;

  /// Distance from the bottom of the slot.
  final double bottom;

  /// The snackbar's horizontal extent inside [slot], in [direction].
  Rect rectIn(Rect slot, TextDirection direction) {
    final left = direction == TextDirection.ltr
        ? slot.left + start
        : slot.right - start - width;
    return Rect.fromLTRB(
      left,
      slot.top,
      left + width,
      math.max(slot.top, slot.bottom - bottom),
    );
  }
}
