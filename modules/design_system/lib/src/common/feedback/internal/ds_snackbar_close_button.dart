import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The snackbar `Close`: `Shared/IconButton` Text with the glyph in
/// `Inverse On Surface`, named by the design-system "Close" string.
class DsSnackbarCloseButton extends StatelessWidget {
  const DsSnackbarCloseButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.dsColors.onInverseSurface;
    return DsActionFrame(
      style: DsActionStyle(
        content: color,
        stateLayer: color,
        focusRing: color,
      ),
      shape: DsShape.shapeFull,
      enabled: true,
      onTap: onPressed,
      semanticLabel: context.designL10n.feedbackClose,
      minSize: const Size.square(DsSize.touchTargetMobile),
      padding: const EdgeInsets.all(DsSpacing.spacing12),
      child: const DsIcon(DsIcons.close),
    );
  }
}
