import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The vertical auto-layout root of a text-entry component: fills the width
/// its parent gives, up to the Figma maximum field width, starting at the
/// leading edge; hugs its children in height. Without a width bound (for
/// example in a `Row` without `Expanded`) it takes the Figma default 320.
///
/// Below the Figma min width of 280 the parent wins, so the field never
/// overflows. No `LayoutBuilder`, so intrinsic-size queries work.
class DsFieldRoot extends StatelessWidget {
  const DsFieldRoot({
    required this.children,
    this.spacing = DsSpacing.spacing8,
    super.key,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    widthFactor: 1,
    heightFactor: 1,
    // Applies only without a width bound: the Figma default width.
    child: LimitedBox(
      maxWidth: DsSize.fieldDefaultWidth,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: DsSize.fieldMinWidth,
          maxWidth: DsSize.fieldMaxWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        ),
      ),
    ),
  );
}
