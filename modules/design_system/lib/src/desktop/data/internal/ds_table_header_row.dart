import 'package:design_system/src/desktop/data/internal/ds_table_columns_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The header row of `Desktop/Table`: at least 56 high on `Surface
/// Container Low`, the cells laid out with the shared column [layout].
class DsTableHeaderRow extends StatelessWidget {
  const DsTableHeaderRow({
    required this.layout,
    required this.cells,
    super.key,
  });

  final DsTableColumnsLayout layout;

  /// The selection header cell (when the layout has one) and one
  /// `DsTableHeaderCell` per column.
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Container(
    width: layout.width,
    constraints: const BoxConstraints(minHeight: DsSize.tableHeaderRow),
    color: context.dsColors.surfaceContainerLow,
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(children: cells),
    ),
  );
}
