import 'package:design_system/src/desktop/data/ds_table_column.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_columns_layout.dart';
import 'package:design_system/src/desktop/internal/ds_interaction_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `.Desktop/Internal/TableRow`: at least 64 high with a 1 `Outline
/// Variant` divider at the bottom. `Surface`; Hovered `Surface Container
/// High`; Pressed and Selected `Surface Container Highest`; Focused a 2 dp
/// `Primary` ring inside; Disabled at 38 %.
///
/// A tap or Enter calls [onActivate] (or, without it, [onToggle]);
/// Space calls [onToggle] and does nothing without it. [onNavigate] gets
/// the other keys (arrows, Home, End)
/// so the table can move focus between rows. In semantics the row is one
/// container with [selected] when it can be selected.
class DsTableRow extends StatelessWidget {
  const DsTableRow({
    required this.layout,
    required this.alignments,
    required this.cells,
    required this.focusNode,
    required this.onNavigate,
    this.selectionCell,
    this.selected = false,
    this.enabled = true,
    this.onActivate,
    this.onToggle,
    super.key,
  });

  final DsTableColumnsLayout layout;
  final List<DsTableAlignment> alignments;
  final List<Widget> cells;
  final Widget? selectionCell;
  final FocusNode focusNode;
  final KeyEventResult Function(KeyEvent event) onNavigate;
  final bool selected;
  final bool enabled;
  final VoidCallback? onActivate;
  final VoidCallback? onToggle;

  KeyEventResult _onKey(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.space) {
      final onToggle = this.onToggle;
      if (onToggle == null) {
        // Space only selects; without selection it neither opens the row
        // nor stops the parents (for example scrolling) from using it.
        return KeyEventResult.skipRemainingHandlers;
      }
      if (event is KeyDownEvent) onToggle();
      return KeyEventResult.handled;
    }
    return onNavigate(event);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final ring = context.dsElevations.focusIndicator.copyWith(
      color: scheme.primary,
    );
    final selectionCell = this.selectionCell;
    final activate = onActivate ?? onToggle;

    return Semantics(
      container: true,
      selected: onToggle != null ? selected : null,
      enabled: enabled,
      button: onActivate != null,
      child: DsInteractionFrame(
        focusNode: focusNode,
        enabled: enabled,
        onTap: activate,
        onKeyEvent: activate == null ? null : _onKey,
        builder: (context, states) {
          final fill = selected || states.contains(WidgetState.pressed)
              ? scheme.surfaceContainerHighest
              : states.contains(WidgetState.hovered)
              ? scheme.surfaceContainerHigh
              : scheme.surface;
          final row = Container(
            width: layout.width,
            constraints: const BoxConstraints(minHeight: DsSize.tableRow),
            decoration: BoxDecoration(color: fill),
            // Painted over the content so the divider and the ring never
            // add to the 64 row.
            foregroundDecoration: BoxDecoration(
              border: states.contains(WidgetState.focused)
                  ? Border.fromBorderSide(ring)
                  : Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                ?selectionCell,
                for (var i = 0; i < cells.length; i++)
                  SizedBox(
                    width: layout.widths[i],
                    child: Align(
                      alignment: alignments[i].alignment,
                      heightFactor: 1,
                      child: cells[i],
                    ),
                  ),
              ],
            ),
          );
          return enabled
              ? row
              : Opacity(opacity: DsState.disabledContent, child: row);
        },
      ),
    );
  }
}
