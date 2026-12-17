import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The perforation row of `Product/Shared/EventCard`: 20 high, its upper
/// half in the card fill (`Surface Container Lowest`), its lower half in
/// the stub tint (`Surface Container`), a dashed `Outline` line 14 in from
/// the edges, and two 20 notches cut out of the card edges — they are
/// holes, so whatever is behind the card shows through them.
///
/// The row paints its own fills (not as ink), so the card's hover and
/// press layer does not show over these 20 dp.
class TicketPerforation extends StatelessWidget {
  const TicketPerforation({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return SizedBox(
      height: DsSize.ticketPerforation,
      width: double.infinity,
      child: CustomPaint(
        painter: _PerforationPainter(
          card: scheme.surfaceContainerLowest,
          stub: scheme.surfaceContainer,
          dash: scheme.outline,
        ),
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({
    required this.card,
    required this.stub,
    required this.dash,
  });

  final Color card;
  final Color stub;
  final Color dash;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, middle), radius: middle))
      ..addOval(
        Rect.fromCircle(center: Offset(size.width, middle), radius: middle),
      );
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Offset.zero & size),
          notches,
        ),
      )
      ..drawRect(Rect.fromLTWH(0, 0, size.width, middle), Paint()..color = card)
      ..drawRect(
        Rect.fromLTWH(0, middle, size.width, size.height - middle),
        Paint()..color = stub,
      )
      ..restore();
    final line = Paint()
      ..color = dash
      ..strokeWidth = DsSize.strokeDefault;
    final end = size.width - DsSize.ticketDashInset;
    for (var x = DsSize.ticketDashInset; x < end; x += DsSize.ticketDash * 2) {
      final to = x + DsSize.ticketDash;
      canvas.drawLine(
        Offset(x, middle),
        Offset(to < end ? to : end, middle),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) =>
      oldDelegate.card != card ||
      oldDelegate.stub != stub ||
      oldDelegate.dash != dash;
}
