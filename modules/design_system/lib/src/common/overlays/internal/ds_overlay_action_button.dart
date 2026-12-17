import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:material_ui/material_ui.dart';

/// A Medium `Shared/Button` of an overlay's `Actions`: runs the action and
/// closes the overlay route with its value when the action closes.
class DsOverlayActionButton<T> extends StatelessWidget {
  const DsOverlayActionButton({
    required this.action,
    required this.type,
    super.key,
  });

  final DsOverlayAction<T> action;
  final DsButtonType type;

  @override
  Widget build(BuildContext context) => DsButton(
    label: action.label,
    type: type,
    tone: action.destructive ? DsActionTone.destructive : DsActionTone.normal,
    loading: action.loading,
    onPressed: action.enabled
        ? () {
            action.onPressed?.call();
            if (action.closes) {
              DsOverlayRoute.close<T>(context, action.value);
            }
          }
        : null,
  );
}
