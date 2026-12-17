import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The container of the pickers: padding 16, scrolling when the height is
/// short, and, when [framed], the Figma
/// surface — `Surface Container Low`, Corner/Extra-large and, when
/// [elevated], `Elevation/3`. Unframed it draws nothing and takes the
/// surface of the sheet, popover or dialog around it. Its own claim on the
/// overlay route stays with the overlay panel around it.
class DsPickerSurface extends StatelessWidget {
  const DsPickerSurface({
    required this.framed,
    required this.child,
    this.elevated = false,
    super.key,
  });

  final bool framed;
  final bool elevated;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Scrolls when the space is short (a landscape sheet, large text).
    final padded = SingleChildScrollView(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: child,
    );
    if (!framed) return padded;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.dsColors.surfaceContainerLow,
        shape: DsShape.shapeExtraLarge,
        shadows: elevated ? context.dsElevations.level3 : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: DsShape.shapeExtraLarge,
        clipBehavior: Clip.antiAlias,
        child: padded,
      ),
    );
  }
}
