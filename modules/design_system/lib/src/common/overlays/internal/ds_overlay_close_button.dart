import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The `Close` of an overlay header: `Shared/IconButton` Text with the
/// `Close` glyph, named by the design-system "Close" string.
class DsOverlayCloseButton extends StatelessWidget {
  const DsOverlayCloseButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DsIconButton(
    icon: DsIcons.close,
    semanticLabel: context.designL10n.feedbackClose,
    type: DsButtonType.text,
    onPressed: onPressed,
  );
}
