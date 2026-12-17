import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Sweep of the indeterminate circular arc in Figma: from −90° to 60°.
const double dsIndeterminateSweep = 150 / 360;

/// The circular `Progress` ring: the [track] ring and a [color] arc that
/// starts at 12 o'clock and covers [sweep] (0–1) of the circle clockwise,
/// both [strokeWidth] wide inside the bounds, with flat ends.
class DsRingPainter extends CustomPainter {
  const DsRingPainter({
    required this.track,
    required this.color,
    required this.sweep,
    required this.strokeWidth,
  });

  final Color track;
  final Color color;
  final double sweep;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * sweep,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(DsRingPainter oldDelegate) =>
      oldDelegate.track != track ||
      oldDelegate.color != color ||
      oldDelegate.sweep != sweep ||
      oldDelegate.strokeWidth != strokeWidth;
}
