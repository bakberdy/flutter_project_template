import 'package:design_system/src/desktop/data/internal/ds_table_columns_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `.Desktop/Internal/TableRowSkeleton`: one 16 high Corner/Extra-small
/// `Surface Container Highest` bone per column (padding 8 · 24), a 16 × 16
/// bone in the selection column (padding 8 · 20), 64 high with the row
/// divider. Decorative: the table announces the loading state.
class DsTableSkeletonRow extends StatelessWidget {
  const DsTableSkeletonRow({required this.layout, super.key});

  final DsTableColumnsLayout layout;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final bone = BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: DsShape.radiusExtraSmall,
    );
    return Container(
      width: layout.width,
      height: DsSize.tableRow,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          if (layout.selection)
            SizedBox(
              width: DsSize.tableSelectionColumn,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: DsSpacing.spacing20,
                  ),
                  child: DecoratedBox(
                    decoration: bone,
                    child: const SizedBox.square(
                      dimension: DsSize.skeletonBone,
                    ),
                  ),
                ),
              ),
            ),
          for (final width in layout.widths)
            SizedBox(
              width: width,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DsSpacing.spacing24,
                ),
                child: DecoratedBox(
                  decoration: bone,
                  child: const SizedBox(
                    width: double.infinity,
                    height: DsSize.skeletonBone,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
