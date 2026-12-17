import 'package:material_ui/material_ui.dart';

/// One button of `DsBottomActionBar` (Figma's exposed `Primary Action`
/// / `Secondary Action` instances): its [label], [onPressed] (null
/// disables it) and [loading] state.
@immutable
class DsBottomAction {
  const DsBottomAction({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
}
