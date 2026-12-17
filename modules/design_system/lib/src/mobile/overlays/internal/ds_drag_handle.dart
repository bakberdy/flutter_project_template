import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The 32 × 4 `Handle` of `Mobile/BottomSheet` in `Outline Variant`. Only
/// a visual cue: dragging works on the whole sheet, and screen readers
/// close it with the close button, an action or the barrier.
class DsDragHandle extends StatelessWidget {
  const DsDragHandle({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.dsColors.outlineVariant,
          borderRadius: DsShape.radiusFull,
        ),
        child: const SizedBox(
          width: DsSize.dragHandleWidth,
          height: DsSize.dragHandleHeight,
        ),
      ),
    ),
  );
}
