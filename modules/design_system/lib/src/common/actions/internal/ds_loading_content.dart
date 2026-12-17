import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:material_ui/material_ui.dart';

/// The content of an action kept in layout but hidden, with the spinner
/// drawn over it, so the action keeps its size while loading.
class DsLoadingContent extends StatelessWidget {
  const DsLoadingContent({
    required this.color,
    required this.child,
    super.key,
  });

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Visibility.maintain(visible: false, child: child),
      DsActionSpinner(color: color),
    ],
  );
}
