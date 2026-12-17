import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Gives a control without a label of its own (a `DsSegmentedControl`, a
/// `DsSearchBar`) the label of `.Desktop/Internal/FilterField`:
/// `label/large` `On Surface Variant` above the control, gap 8.
///
/// Select and date fields in a `DsFilterRow` draw this label themselves
/// and need no wrapper. The label is not read by screen readers: the
/// [child] carries its own accessible name (`semanticLabel`).
class DsFilterField extends StatelessWidget {
  const DsFilterField({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DsSpacing.spacing8,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: context.dsText.labelLarge?.copyWith(
            color: context.dsColors.onSurfaceVariant,
          ),
        ),
      ),
      child,
    ],
  );
}
