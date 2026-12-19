import 'package:design_system/src/common/containers/ds_container.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The surface of `Shared/Container`, `Shared/Card` and `Shared/Callout`:
/// Corner/Large, the fill and elevation of [appearance], [child] clipped to
/// the corners, and on top of it the `Outline Variant` stroke (outlined)
/// and the optional 2 dp inner focus ring, so content never covers them.
///
/// [background] replaces the fill of the appearance (the card's hovered
/// and pressed variants, the callout's `Surface Container`).
class DsSurface extends StatelessWidget {
  const DsSurface({
    required this.appearance,
    required this.child,
    this.background,
    this.focusRing = false,
    super.key,
  });

  final DsContainerAppearance appearance;
  final Color? background;
  final bool focusRing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final fill =
        background ??
        switch (appearance) {
          DsContainerAppearance.filled => scheme.surfaceContainerHighest,
          DsContainerAppearance.outlined => scheme.surface,
          DsContainerAppearance.elevated => scheme.surfaceContainerLow,
        };

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: DsShape.shapeLarge,
        shadows: appearance == DsContainerAppearance.elevated
            ? context.dsElevations.level1
            : const [],
      ),
      child: DecoratedBox(
        decoration: focusRing
            ? ShapeDecoration(
                shape: DsShape.shapeLarge.copyWith(
                  side: context.dsElevations.focusIndicator,
                ),
              )
            : const BoxDecoration(),
        position: DecorationPosition.foreground,
        child: DecoratedBox(
          decoration: appearance == DsContainerAppearance.outlined
              ? ShapeDecoration(
                  shape: DsShape.shapeLarge.copyWith(
                    side: BorderSide(
                      color: scheme.outlineVariant,
                      // The token decides the width, not Flutter's default.
                      // ignore: avoid_redundant_argument_values
                      width: DsSize.strokeDefault,
                    ),
                  ),
                )
              : const BoxDecoration(),
          position: DecorationPosition.foreground,
          child: ClipRRect(borderRadius: DsShape.radiusLarge, child: child),
        ),
      ),
    );
  }
}
