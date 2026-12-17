import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `.Shared/Internal/Spinner`: the loading indicator of actions, in the
/// label color it is given. With a [value] (0–1) it is a determinate
/// ring instead.
class DsActionSpinner extends StatelessWidget {
  const DsActionSpinner({required this.color, this.value, super.key});

  final Color color;

  /// Progress from 0 to 1; null spins indefinitely.
  final double? value;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: DsSize.progressCircular,
    child: CircularProgressIndicator(
      value: value,
      color: color,
      // Figma draws the arc only; a clear track hides the theme's
      // `circularTrackColor`.
      backgroundColor: color.withValues(alpha: 0),
      strokeWidth: DsSize.progressCircularStroke,
    ),
  );
}
