import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Radio` `Indicator`: a 24 circle with a stroke of 2, `Primary`
/// with a 12 `Selected Dot` when selected, `On Surface Variant` otherwise.
class DsRadioIndicator extends StatelessWidget {
  const DsRadioIndicator({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            width: DsSize.strokeEmphasized,
          ),
        ),
      ),
      child: SizedBox.square(
        dimension: DsSize.selectionIndicator,
        child: selected
            ? Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: scheme.primary,
                  ),
                  child: const SizedBox.square(dimension: DsSize.radioDot),
                ),
              )
            : null,
      ),
    );
  }
}
