import 'dart:math' as math;

import 'package:design_system/src/common/overlays/ds_popover_placement.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Child ids of [DsPopoverLayout]: the surface and one arrow per
/// direction (only the arrow of the chosen side gets a size).
enum DsPopoverSlot { surface, arrowUp, arrowDown, arrowLeft, arrowRight }

/// Places a popover surface beside [anchor] inside [bounds]: on the side
/// of [placement] when the surface fits there, otherwise on the side with
/// more room; centred on the anchor and clamped to [bounds]. With [arrow]
/// the 16 × 8 pointer sits between surface and anchor, aimed at the
/// anchor's centre and kept clear of the surface's rounded corners.
class DsPopoverLayout extends MultiChildLayoutDelegate {
  DsPopoverLayout({
    required this.anchor,
    required this.bounds,
    required this.placement,
    required this.textDirection,
    required this.arrow,
    required this.gap,
    this.alignEnd = false,
  });

  final Rect anchor;
  final Rect bounds;
  final DsPopoverPlacement placement;
  final TextDirection textDirection;
  final bool arrow;
  final double gap;

  /// Above or below the anchor: the surface's end edge (right in LTR, left
  /// in RTL) on the anchor's end edge instead of centred, still clamped to
  /// [bounds]. Ignored for start and end placements, which centre the
  /// surface vertically on the anchor.
  final bool alignEnd;

  @override
  void performLayout(Size size) {
    final window = Offset.zero & size;
    // Insets larger than the window leave no area: use the whole window.
    final clipped = bounds.intersect(window);
    final area = clipped.width > 0 && clipped.height > 0 ? clipped : window;
    final pointer = arrow ? DsSize.popoverArrowHeight : 0.0;
    final reach = gap + pointer;
    final rtl = textDirection == TextDirection.rtl;

    final vertical =
        placement == DsPopoverPlacement.top ||
        placement == DsPopoverPlacement.bottom;
    // The preferred side in physical terms: true = after the anchor
    // (below / right).
    final preferAfter = switch (placement) {
      DsPopoverPlacement.bottom => true,
      DsPopoverPlacement.top => false,
      DsPopoverPlacement.end => !rtl,
      DsPopoverPlacement.start => rtl,
    };

    final double spaceBefore;
    final double spaceAfter;
    if (vertical) {
      spaceBefore = anchor.top - area.top - reach;
      spaceAfter = area.bottom - anchor.bottom - reach;
    } else {
      spaceBefore = anchor.left - area.left - reach;
      spaceAfter = area.right - anchor.right - reach;
    }
    final most = math.max(0, math.max(spaceBefore, spaceAfter)).toDouble();

    final surface = layoutChild(
      DsPopoverSlot.surface,
      vertical
          ? BoxConstraints(maxWidth: area.width, maxHeight: most)
          : BoxConstraints(maxWidth: most, maxHeight: area.height),
    );
    final extent = vertical ? surface.height : surface.width;
    final preferredSpace = preferAfter ? spaceAfter : spaceBefore;
    final after = extent <= preferredSpace
        ? preferAfter
        : spaceAfter >= spaceBefore;

    final double x;
    final double y;
    if (vertical) {
      final double start;
      if (!alignEnd) {
        start = anchor.center.dx - surface.width / 2;
      } else if (rtl) {
        start = anchor.left;
      } else {
        start = anchor.right - surface.width;
      }
      x = _clamp(
        start,
        area.left,
        area.right - surface.width,
      );
      y = after ? anchor.bottom + reach : anchor.top - reach - surface.height;
    } else {
      y = _clamp(
        anchor.center.dy - surface.height / 2,
        area.top,
        area.bottom - surface.height,
      );
      x = after ? anchor.right + reach : anchor.left - reach - surface.width;
    }
    positionChild(DsPopoverSlot.surface, Offset(x, y));

    const corner = DsShape.large;
    final along = vertical ? surface.width : surface.height;
    // A surface too small for the pointer between its corners gets none.
    final fits = along >= 2 * corner + DsSize.popoverArrowWidth;
    final chosen = !arrow || !fits
        ? null
        : vertical
        ? (after ? DsPopoverSlot.arrowUp : DsPopoverSlot.arrowDown)
        : (after ? DsPopoverSlot.arrowLeft : DsPopoverSlot.arrowRight);
    for (final slot in DsPopoverSlot.values.skip(1)) {
      if (!hasChild(slot)) continue;
      if (slot != chosen) {
        layoutChild(slot, BoxConstraints.tight(Size.zero));
        positionChild(slot, Offset.zero);
        continue;
      }
      if (vertical) {
        layoutChild(
          slot,
          BoxConstraints.tight(
            const Size(
              DsSize.popoverArrowWidth,
              DsSize.popoverArrowHeight,
            ),
          ),
        );
        final ax = _clamp(
          anchor.center.dx - DsSize.popoverArrowWidth / 2,
          x + corner,
          x + surface.width - corner - DsSize.popoverArrowWidth,
        );
        positionChild(
          slot,
          Offset(ax, after ? y - pointer : y + surface.height),
        );
      } else {
        layoutChild(
          slot,
          BoxConstraints.tight(
            const Size(
              DsSize.popoverArrowHeight,
              DsSize.popoverArrowWidth,
            ),
          ),
        );
        final ay = _clamp(
          anchor.center.dy - DsSize.popoverArrowWidth / 2,
          y + corner,
          y + surface.height - corner - DsSize.popoverArrowWidth,
        );
        positionChild(
          slot,
          Offset(after ? x - pointer : x + surface.width, ay),
        );
      }
    }
  }

  /// Clamps [value] to [min]–[max], preferring [min] when the range is
  /// empty (the surface is wider than the area).
  static double _clamp(double value, double min, double max) =>
      max < min ? min : value.clamp(min, max);

  @override
  bool shouldRelayout(DsPopoverLayout oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.bounds != bounds ||
      oldDelegate.placement != placement ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.arrow != arrow ||
      oldDelegate.gap != gap ||
      oldDelegate.alignEnd != alignEnd;
}
