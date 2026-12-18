import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// A horizontal fling over a month grid: towards the start edge shows the
/// next month (1), towards the end edge the previous one (-1), mirrored in
/// right-to-left text. Taps on the days still go through.
class DsMonthSwipe extends StatelessWidget {
  const DsMonthSwipe({
    required this.onSwipe,
    required this.child,
    super.key,
  });

  final ValueChanged<int> onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < kMinFlingVelocity) return;
        final towardsStart = rtl ? velocity > 0 : velocity < 0;
        onSwipe(towardsStart ? 1 : -1);
      },
      child: child,
    );
  }
}
