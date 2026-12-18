import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The snackbar `Action`: `Shared/Button/Text` Small with its label,
/// state layer and focus ring in `Tertiary Container`, readable on
/// `Inverse Surface`.
class DsSnackbarActionButton extends StatelessWidget {
  const DsSnackbarActionButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// Horizontal padding of the button, for width estimates.
  static const double sidePadding = DsSpacing.spacing12;

  @override
  Widget build(BuildContext context) {
    final color = context.dsColors.tertiaryContainer;
    return DsActionFrame(
      style: DsActionStyle(
        content: color,
        stateLayer: color,
        focusRing: color,
      ),
      shape: DsShape.shapeFull,
      enabled: true,
      onTap: onPressed,
      minSize: const Size(DsSize.buttonMinWidth, DsSize.buttonSmall),
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
        vertical: DsSpacing.spacing8,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.dsText.labelLarge?.copyWith(color: color),
      ),
    );
  }
}
