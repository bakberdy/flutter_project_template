import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_states.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The raised ⊕ of `Product/Mobile/BottomNavigation` («Создать встречу»):
/// a 64 circle in `Brand` (Elevation 3) holding `Add` 28 in `On Brand`,
/// and [label] in `label/medium` `On Surface Variant` 10 below it,
/// ellipsized to the width it is given (the 72 slot of the bar).
///
/// Circle and label are one action (one Tab stop, one button named by
/// [label]); hover and press draw the `On Brand` state layer and keyboard
/// focus a 2 dp `Primary` ring on the circle. It is never selected. Lives
/// in the design system because it is built on the action frame, like the
/// vertical `DsNavigationItem`.
class DsCreateDestination extends StatelessWidget {
  const DsCreateDestination({
    required this.label,
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'The create action needs a label');

  final String label;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return DsActionFrame(
      style: DsActionStyle(
        content: scheme.onSurfaceVariant,
        stateLayer: context.dsBrand.onBrand,
        focusRing: scheme.primary,
      ),
      shape: const RoundedRectangleBorder(),
      enabled: true,
      onTap: onPressed,
      focusNode: focusNode,
      delegateStates: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Circle(),
          const SizedBox(
            height:
                DsSize.bottomNavigationCreateLabelTop -
                DsSize.bottomNavigationCreateTop -
                DsSize.bottomNavigationCreateButton,
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.dsText.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          // Keeps a small gap under the label inside the hit area.
          const SizedBox(height: DsSpacing.spacing4),
        ],
      ),
    );
  }
}

/// The 64 circle with the state layer and focus ring the frame hands down.
class _Circle extends StatelessWidget {
  const _Circle();

  @override
  Widget build(BuildContext context) {
    final brand = context.dsBrand;
    final states = DsActionStates.maybeOf(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const CircleBorder(),
        color: brand.brand,
        shadows: context.dsElevations.level3,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: CircleBorder(side: states?.focusRing ?? BorderSide.none),
          color: states?.stateLayer,
        ),
        child: SizedBox.square(
          dimension: DsSize.bottomNavigationCreateButton,
          child: Center(
            child: DsIcon(
              DsIcons.add,
              size: DsSize.bottomNavigationCreateIcon,
              color: brand.onBrand,
            ),
          ),
        ),
      ),
    );
  }
}
