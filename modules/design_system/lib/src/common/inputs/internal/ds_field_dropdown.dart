import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The surface of an editable field's suggestions (Figma `Dropdown` of
/// `Shared/SelectField`: `Shared/Popover` + `Shared/Menu`):
/// `Surface Container Low`, 1 dp `Outline Variant`, `Elevation/2`,
/// Corner/Large, padding 8, rows 4 apart.
class DsFieldDropdown extends StatelessWidget {
  const DsFieldDropdown({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: DsShape.radiusLarge,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        shadows: context.dsElevations.level2,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: DsShape.shapeLarge,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing4,
            children: children,
          ),
        ),
      ),
    );
  }
}
