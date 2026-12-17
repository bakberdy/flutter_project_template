import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';

/// The stage of an overlay use case: a button that opens the overlay with
/// its own context, so popovers and menus anchor to it and sheets and
/// dialogs open in the theme chosen in the addon.
class OverlayLauncher extends StatelessWidget {
  const OverlayLauncher({
    required this.label,
    required this.onOpen,
    super.key,
  });

  final String label;
  final void Function(BuildContext anchorContext) onOpen;

  @override
  Widget build(BuildContext context) => ActionStage(
    width: DsSize.referenceWidthMobile,
    child: Builder(
      builder: (anchorContext) => DsButton(
        label: label,
        expand: false,
        onPressed: () => onOpen(anchorContext),
      ),
    ),
  );
}
