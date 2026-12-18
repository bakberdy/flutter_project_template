import 'package:design_system/src/common/selection/ds_checkbox.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Checkbox` `Indicator`: 24 × 24, Corner/Extra-small, stroke 2;
/// filled `Primary` with an `On Primary` check (18) or bar (12 × 2) when
/// not unchecked, `On Surface Variant` outline when unchecked.
class DsCheckboxIndicator extends StatelessWidget {
  const DsCheckboxIndicator({required this.selection, super.key});

  final DsCheckboxSelection selection;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final filled = selection != DsCheckboxSelection.unchecked;
    final stroke = filled ? scheme.primary : scheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: filled ? scheme.primary : null,
        shape: DsShape.shapeExtraSmall.copyWith(
          side: BorderSide(color: stroke, width: DsSize.strokeEmphasized),
        ),
      ),
      child: SizedBox.square(
        dimension: DsSize.selectionIndicator,
        child: Center(
          child: switch (selection) {
            DsCheckboxSelection.unchecked => null,
            DsCheckboxSelection.checked => DsIcon(
              DsIcons.check,
              size: DsSize.checkboxMark,
              color: scheme.onPrimary,
            ),
            DsCheckboxSelection.indeterminate => SizedBox(
              width: DsSize.checkboxDashWidth,
              height: DsSize.checkboxDashHeight,
              child: ColoredBox(color: scheme.onPrimary),
            ),
          },
        ),
      ),
    );
  }
}
