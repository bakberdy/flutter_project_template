import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/StepIndicator`: compact progress through a flow of [count]
/// steps, for example registration.
///
/// The design-system text "Step k of n" in `label/large` `On Surface`
/// above [count] segments 4 high (Corner/Full, gap 8) filling the width;
/// segments up to the current step are `Primary`, the rest `Surface
/// Container High`. Screen readers read the text only, as a live region,
/// so a change of step is announced.
class DsStepIndicator extends StatelessWidget {
  const DsStepIndicator({
    required this.count,
    required this.currentIndex,
    super.key,
  }) : assert(count >= 2 && count <= 5, 'A step indicator has 2 to 5 steps'),
       assert(
         currentIndex >= 0 && currentIndex < count,
         'currentIndex must point to a step',
       );

  /// Number of steps (Figma 3).
  final int count;

  /// Figma `Current`, 0-based.
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return DsFiniteWidth(
      fallback: DsSize.stepIndicatorDefaultWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              context.designL10n.stepIndicatorText(currentIndex + 1, count),
              style: context.dsText.labelLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: DsSpacing.spacing8),
          Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const SizedBox(width: DsSpacing.spacing8),
                Expanded(
                  child: SizedBox(
                    height: DsSize.stepIndicatorSegment,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i <= currentIndex
                            ? scheme.primary
                            : scheme.surfaceContainerHigh,
                        borderRadius: DsShape.radiusFull,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
