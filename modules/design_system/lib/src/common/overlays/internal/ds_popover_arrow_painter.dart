import 'package:material_ui/material_ui.dart';

/// The 16 × 8 `Anchor pointer` of `Shared/Popover`: a triangle in the
/// surface colour whose tip points along [direction] (towards the anchor).
/// Paints nothing at zero size.
class DsPopoverArrowPainter extends CustomPainter {
  const DsPopoverArrowPainter({
    required this.direction,
    required this.color,
  });

  final AxisDirection direction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final path = switch (direction) {
      AxisDirection.up =>
        Path()
          ..moveTo(0, h)
          ..lineTo(w / 2, 0)
          ..lineTo(w, h),
      AxisDirection.down =>
        Path()
          ..moveTo(0, 0)
          ..lineTo(w / 2, h)
          ..lineTo(w, 0),
      AxisDirection.left =>
        Path()
          ..moveTo(w, 0)
          ..lineTo(0, h / 2)
          ..lineTo(w, h),
      AxisDirection.right =>
        Path()
          ..moveTo(0, 0)
          ..lineTo(w, h / 2)
          ..lineTo(0, h),
    };
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(DsPopoverArrowPainter oldDelegate) =>
      oldDelegate.direction != direction || oldDelegate.color != color;
}
