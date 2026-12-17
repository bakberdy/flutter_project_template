import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The `Background` vector of `Product/Mobile/BottomNavigation`: a bar
/// filling the rect with Corner/ExtraLarge corners and, with [bump], a
/// [DsSize.bottomNavigationBumpWidth] wide bump centred on its top edge:
/// the bar then starts [rise] (108 − 80) below the top of the rect and the
/// bump rises to the top (behind the raised ⊕). A rect too narrow for the
/// bump and both corners draws the plain bar.
///
/// The bump follows the Figma vector path; its control points are given
/// in dp from the centre of the bump.
class BottomNavigationShape extends ShapeBorder {
  const BottomNavigationShape({required this.bump});

  final bool bump;

  /// Height of the bump above the bar.
  static const double rise =
      DsSize.bottomNavigationHeight - DsSize.bottomNavigationBarHeight;

  /// Narrowest bar that holds the bump and both corners.
  static const double minBumpWidth =
      DsSize.bottomNavigationBumpWidth + 2 * DsShape.extraLarge;

  // Figma path (408 × 108 frame, centre x 204, bar top y 28): the curve
  // from (136, 28) via (150, 28) (156, 22) to (162, 14), via (171, 4)
  // (186, 0) to the top (204, 0), then mirrored.
  static const double _halfWidth = DsSize.bottomNavigationBumpWidth / 2;
  static const double _c1x = 54;
  static const double _c2x = 48;
  static const double _c2y = 6;
  static const double _midX = 42;
  static const double _midY = 14;
  static const double _c3x = 33;
  static const double _c3y = 24;
  static const double _c4x = 18;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const radius = Radius.circular(DsShape.extraLarge);
    const r = DsShape.extraLarge;
    final w = rect.width;
    final h = rect.height;
    final withBump = bump && w >= minBumpWidth && h > rise;
    final top = withBump ? rise : 0.0;
    const peak = 0.0;
    final cx = w / 2;
    final path = Path()..moveTo(r, top);
    if (withBump) {
      path
        ..lineTo(cx - _halfWidth, top)
        ..cubicTo(
          cx - _c1x,
          top,
          cx - _c2x,
          top - _c2y,
          cx - _midX,
          top - _midY,
        )
        ..cubicTo(cx - _c3x, top - _c3y, cx - _c4x, peak, cx, peak)
        ..cubicTo(
          cx + _c4x,
          peak,
          cx + _c3x,
          top - _c3y,
          cx + _midX,
          top - _midY,
        )
        ..cubicTo(cx + _c2x, top - _c2y, cx + _c1x, top, cx + _halfWidth, top);
    }
    path
      ..lineTo(w - r, top)
      ..arcToPoint(Offset(w, top + r), radius: radius)
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: radius)
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: radius)
      ..lineTo(0, top + r)
      ..arcToPoint(Offset(r, top), radius: radius)
      ..close();
    return path.shift(rect.topLeft);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  bool operator ==(Object other) =>
      other is BottomNavigationShape && other.bump == bump;

  @override
  int get hashCode => bump.hashCode;
}
