import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/FAB`.
enum DsFabType {
  /// Icon only, fixed 56 × 56; [DsFab.label] is its accessible name.
  regular,

  /// Icon and label, 56 high, hugging the label.
  extended,
}

/// `Shared/FAB`: the main action of a screen, one per screen.
///
/// Placement (bottom right above the navigation, collapsing on scroll) is
/// the parent's job.
class DsFab extends StatelessWidget {
  const DsFab({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.type = DsFabType.regular,
    super.key,
  }) : assert(label != '', 'A FAB needs a label');

  /// Figma `Icon`.
  final DsIcons icon;

  /// Figma `Label`: shown by [DsFabType.extended], the accessible name of
  /// both types.
  final String label;

  final VoidCallback? onPressed;
  final DsFabType type;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final enabled = onPressed != null;
    final style = enabled
        ? DsActionStyle(
            background: scheme.primary,
            content: scheme.onPrimary,
            stateLayer: scheme.onPrimary,
            focusRing: scheme.onPrimary,
            shadows: context.dsElevations.level3,
          )
        : DsActionStyle.disabled(scheme, focusRing: scheme.onPrimary);

    return switch (type) {
      DsFabType.regular => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: DsActionFrame(
          style: style,
          shape: DsShape.shapeLarge,
          enabled: enabled,
          onTap: onPressed,
          semanticLabel: label,
          minSize: const Size.square(DsSize.fab),
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: DsIcon(icon),
        ),
      ),
      DsFabType.extended => DsActionFrame(
        style: style,
        shape: DsShape.shapeLarge,
        enabled: enabled,
        onTap: onPressed,
        minSize: const Size(DsSize.fab, DsSize.fab),
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.spacing16,
          DsSpacing.spacing16,
          DsSpacing.spacing20,
          DsSpacing.spacing16,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: DsSpacing.spacing12,
          children: [
            DsIcon(icon),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.dsText.labelLarge?.copyWith(
                  color: style.content,
                ),
              ),
            ),
          ],
        ),
      ),
    };
  }
}
