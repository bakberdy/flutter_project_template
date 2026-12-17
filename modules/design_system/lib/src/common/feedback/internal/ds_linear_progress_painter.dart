import 'package:material_ui/material_ui.dart';

/// Share of the track the indeterminate `Progress` segment covers, and
/// where the static (reduced-motion) frame of Figma draws it.
const double dsIndeterminateSegment = 1 / 3;

/// The fill of the linear `Progress` track: a fully rounded bar.
///
/// Determinate: from the leading edge over [value] (0–1) of the width.
/// Indeterminate ([value] null): a [dsIndeterminateSegment] long
/// segment whose leading edge sits at [phase] (0–1) of its travel from
/// fully before the track to fully after it.
class DsLinearProgressPainter extends CustomPainter {
  const DsLinearProgressPainter({
    required this.color,
    required this.textDirection,
    this.value,
    this.phase = 0,
  });

  final Color color;
  final TextDirection textDirection;
  final double? value;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final value = this.value;
    final double start;
    final double width;
    if (value != null) {
      start = 0;
      width = size.width * value;
    } else {
      width = size.width * dsIndeterminateSegment;
      start = -width + (size.width + width) * phase;
    }
    if (width <= 0) return;
    final left = textDirection == TextDirection.ltr
        ? start
        : size.width - start - width;
    final radius = Radius.circular(size.height / 2);
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, radius))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, width, size.height),
          radius,
        ),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(DsLinearProgressPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.value != value ||
      oldDelegate.phase != phase;
}
