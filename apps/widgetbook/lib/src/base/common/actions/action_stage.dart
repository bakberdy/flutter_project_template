import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an action inside an outlined container of [width], so hug and
/// fill behaviour can be checked by eye: hugging actions keep their content
/// width, filling actions reach both edges.
///
/// The container never exceeds the screen: on a phone narrower than [width]
/// it shrinks to the space left inside the page padding, so a use case
/// looks as it will in the app instead of running off the edge. The page
/// scrolls vertically when the content is taller than the screen.
class ActionStage extends StatelessWidget {
  const ActionStage({required this.width, required this.child, super.key});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const padding = DsSpacing.spacing16;
      final available = math.max<double>(0, constraints.maxWidth - padding * 2);
      return SingleChildScrollView(
        padding: const EdgeInsets.all(padding),
        child: Align(
          alignment: Alignment.topLeft,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: context.dsColors.outlineVariant),
            ),
            child: SizedBox(
              width: math.min(width, available),
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
}
