import 'package:design_system/src/desktop/data/ds_table_column.dart';
import 'package:design_system/src/desktop/internal/ds_interaction_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// One column header of `Desktop/Table`: padding 4 · 16, gap 8, the label
/// in `label/large` `On Surface` (wraps). A sortable header
/// ([onSort]) is a button with a hover layer and the focus ring; the
/// sorted one ([ascending] not null) shows `Expand Less` (ascending) or
/// `Expand More` (descending) and announces the order.
class DsTableHeaderCell extends StatelessWidget {
  const DsTableHeaderCell({
    required this.label,
    required this.width,
    required this.alignment,
    this.onSort,
    this.ascending,
    super.key,
  });

  final String label;
  final double width;
  final DsTableAlignment alignment;
  final VoidCallback? onSort;

  /// Sort order of a sorted column; null when the column is not sorted.
  final bool? ascending;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final l10n = context.designL10n;
    final ascending = this.ascending;
    final order = switch (ascending) {
      true => l10n.tableSortedAscending,
      false => l10n.tableSortedDescending,
      null => null,
    };
    final ring = context.dsElevations.focusIndicator.copyWith(
      color: scheme.primary,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing8,
      children: [
        Flexible(
          child: Text(
            label,
            textAlign: alignment.textAlign,
            style: context.dsText.labelLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        if (ascending != null)
          DsIcon(
            ascending ? DsIcons.expandLess : DsIcons.expandMore,
            size: DsSize.iconSmall,
            color: scheme.onSurface,
          ),
      ],
    );

    return SizedBox(
      width: width,
      child: Semantics(
        container: true,
        button: onSort != null,
        value: order,
        child: DsInteractionFrame(
          onTap: onSort,
          builder: (context, states) => Container(
            constraints: const BoxConstraints(
              minHeight: DsSize.tableHeaderRow,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpacing.spacing16,
              vertical: DsSpacing.spacing4,
            ),
            alignment: alignment.alignment,
            decoration: BoxDecoration(
              color: states.contains(WidgetState.pressed)
                  ? scheme.onSurface.withValues(alpha: DsState.pressed)
                  : states.contains(WidgetState.hovered)
                  ? scheme.onSurface.withValues(alpha: DsState.hover)
                  : null,
            ),
            foregroundDecoration: states.contains(WidgetState.focused)
                ? BoxDecoration(border: Border.fromBorderSide(ring))
                : null,
            child: content,
          ),
        ),
      ),
    );
  }
}
