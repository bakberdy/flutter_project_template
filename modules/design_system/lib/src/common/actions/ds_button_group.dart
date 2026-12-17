import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Orientation` of `Shared/ButtonGroup`.
enum DsButtonGroupOrientation { horizontal, vertical }

/// `Shared/ButtonGroup`: related actions of one size with an 8 dp gap.
///
/// Horizontal: the children share the width equally. Vertical: they are
/// stacked and stretched to the full width. The group fills the width of
/// its parent, so a horizontal group needs a bounded width. Availability is
/// set on each child.
class DsButtonGroup extends StatelessWidget {
  const DsButtonGroup({
    required this.children,
    this.orientation = DsButtonGroupOrientation.horizontal,
    super.key,
  });

  /// Usually `DsButton`s of one type and size.
  final List<Widget> children;
  final DsButtonGroupOrientation orientation;

  @override
  Widget build(BuildContext context) => switch (orientation) {
    DsButtonGroupOrientation.horizontal => Row(
      spacing: DsSpacing.spacing8,
      children: [for (final child in children) Expanded(child: child)],
    ),
    DsButtonGroupOrientation.vertical => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: children,
    ),
  };
}
