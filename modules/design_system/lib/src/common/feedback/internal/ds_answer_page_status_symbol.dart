import 'dart:math' as math;

import 'package:design_system/src/common/feedback/internal/ds_loop.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Status Symbol` of `Shared/AnswerPage` `Status=Loading`: the
/// `Status/Loading` icon, 56 in `Primary`, in a 64 box (padding 4), turning
/// once per loop. Under reduced motion it stands still; the title says
/// what is loading. Decorative.
class DsAnswerPageStatusSymbol extends StatelessWidget {
  const DsAnswerPageStatusSymbol({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.dsColors.primary;
    return SizedBox.square(
      dimension: DsSize.answerPageStatusSymbol,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing4),
        child: DsLoop(
          builder: (context, phase) => Transform.rotate(
            angle: phase * 2 * math.pi,
            child: DsIcon(
              DsIcons.statusLoading,
              size: DsSize.answerPageStatusIcon,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
