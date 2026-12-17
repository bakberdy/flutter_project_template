import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/feedback/ds_progress.dart';
import 'package:design_system/src/common/feedback/internal/ds_shimmer.dart';
import 'package:design_system/src/common/selection/ds_checkbox.dart';
import 'package:design_system/src/desktop/data/ds_table_column.dart';
import 'package:design_system/src/desktop/data/ds_table_message.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_bulk_bar.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_columns_layout.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_header_cell.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_header_row.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_row.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_selection_cell.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_skeleton_row.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_status.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/Table`: the admin data table, rows and cells set by data.
///
/// A column on `Surface` (gap 16, no inset: the header, the rows and the
/// pagination share the edges the page gives them) of the
/// optional [header] (`DsTableHeader`, Figma `Show Header`), the bulk
/// bar while rows are selected, the table and the optional [pagination]
/// (`DsDesktopPagination`). The table is a 56 header row on `Surface
/// Container Low` and one 64 row per item of [rows], each cell built by
/// its column's `cellBuilder`.
///
/// Columns keep their widths ([DsTableColumn.width]; flex columns share
/// the space left over); when they are wider than the table, it scrolls
/// horizontally and the header row scrolls with the rows (Figma Compact);
/// the scrollbar has its own strip under the rows and never covers one.
/// With a bounded height the header row stays while the rows scroll under
/// it; with an unbounded height the table grows with its rows.
///
/// Figma `Content`:
/// - Data: the rows.
/// - Loading ([loading]) without rows: [loadingRowCount] skeleton rows and
///   a "Loading table" announcement. With rows (a reload, sort or page
///   change) the rows stay and a 4 high indeterminate progress line shows
///   above the table.
/// - Error ([error] not null): its status block with the retry action;
///   wins over the others.
/// - Empty (no [rows]): the [empty] status block.
/// The pagination is hidden in Empty and Error.
///
/// Selection (Figma `Selection=Some`): with [selected] and
/// [onSelectionChanged] a checkbox column comes first; the header checkbox
/// selects every enabled row or clears them (Indeterminate while some are
/// selected). With [bulkLabel] the bulk bar shows a clear-selection
/// button (calls [onSelectionChanged] with an empty set), the label and
/// [bulkActions] while rows of this page are selected (not in Empty or
/// Error).
///
/// Keyboard: a row that can be activated ([onRowTap]) or selected is a Tab
/// stop; ↑ / ↓ move to the previous / next enabled row, Home / End to the
/// first / last; Enter calls [onRowTap] (else toggles the selection) and
/// Space toggles the selection. The focused row scrolls into view. Rows
/// that [isRowEnabled] rejects are drawn at 38 % and ignore input.
///
/// Rows are built eagerly: pages come from the server, so a table holds
/// one page.
class DsTable<T> extends StatefulWidget {
  const DsTable({
    required this.columns,
    required this.rows,
    required this.empty,
    this.header,
    this.pagination,
    this.loading = false,
    this.error,
    this.selected,
    this.onSelectionChanged,
    this.bulkLabel,
    this.bulkActions = const [],
    this.onRowTap,
    this.isRowEnabled,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.loadingRowCount = 4,
    super.key,
  }) : assert(columns.length > 0, 'A table needs columns'),
       assert(
         (selected == null) == (onSelectionChanged == null),
         'selected and onSelectionChanged go together',
       ),
       assert(loadingRowCount > 0, 'Show at least one skeleton row');

  final List<DsTableColumn<T>> columns;
  final List<T> rows;

  /// Figma `Content=Empty` texts.
  final DsTableMessage empty;

  /// Figma `Content=Error` texts; null when there is no error.
  final DsTableMessage? error;

  /// Figma `Content=Loading`.
  final bool loading;

  /// Figma `Header` (`Show Header`); usually a `DsTableHeader`.
  final Widget? header;

  /// Figma `Desktop/Pagination`; usually a `DsDesktopPagination`.
  final Widget? pagination;

  /// The selected rows; with [onSelectionChanged] shows the selection
  /// column.
  final Set<T>? selected;
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Text of the bulk bar, for example «Выбрано: 2»; null shows no bar.
  final String? bulkLabel;

  /// Actions of the bulk bar: `DsButton(type: outlined, size: small,
  /// expand: false)`, `tone: destructive` for destructive ones. They hug
  /// their labels on the bar's row and wrap under the label when narrow.
  final List<Widget> bulkActions;

  final ValueChanged<T>? onRowTap;

  /// Whether a row takes input; null enables every row.
  final bool Function(T row)? isRowEnabled;

  /// Index in [columns] of the sorted column; null when none is sorted.
  final int? sortColumnIndex;
  final bool sortAscending;

  final int loadingRowCount;

  @override
  State<DsTable<T>> createState() => _DsTableState<T>();
}

class _DsTableState<T> extends State<DsTable<T>> {
  final ScrollController _horizontal = ScrollController();
  final ScrollController _vertical = ScrollController();

  /// One focus node per data row, keyed by the row so focus follows the
  /// row when the rows are sorted or replaced.
  final Map<T, FocusNode> _rowNodes = {};

  @override
  void didUpdateWidget(DsTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final rows = widget.rows.toSet();
    final gone = [
      for (final row in _rowNodes.keys)
        if (!rows.contains(row)) row,
    ];
    if (gone.isEmpty) return;
    final nodes = [for (final row in gone) ?_rowNodes.remove(row)];
    // The rows still hold their nodes during this build; dispose after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in nodes) {
        node.dispose();
      }
    });
  }

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    for (final node in _rowNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _nodeFor(T row) =>
      _rowNodes[row] ??= FocusNode(debugLabel: 'Table row');

  bool get _selectable => widget.onSelectionChanged != null;

  bool _enabled(T row) => widget.isRowEnabled?.call(row) ?? true;

  bool _interactive(T row) =>
      _enabled(row) && (widget.onRowTap != null || _selectable);

  void _toggle(T row) {
    final selected = {...?widget.selected};
    if (!selected.remove(row)) selected.add(row);
    widget.onSelectionChanged?.call(selected);
  }

  void _toggleAll() {
    final enabled = widget.rows.where(_enabled);
    final selected = {...?widget.selected};
    if (enabled.every(selected.contains)) {
      selected.removeAll(enabled);
    } else {
      selected.addAll(enabled);
    }
    widget.onSelectionChanged?.call(selected);
  }

  DsCheckboxSelection _allSelection() {
    final selected = widget.selected ?? const {};
    final enabled = widget.rows.where(_enabled).toList();
    final count = enabled.where(selected.contains).length;
    if (count == 0) return DsCheckboxSelection.unchecked;
    return count == enabled.length
        ? DsCheckboxSelection.checked
        : DsCheckboxSelection.indeterminate;
  }

  /// Moves focus from row [index] for an arrow, Home or End key.
  KeyEventResult _navigate(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rows = widget.rows;
    final key = event.logicalKey;
    int? target;
    if (key == LogicalKeyboardKey.arrowDown) {
      target = _nextInteractive(index + 1, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      target = _nextInteractive(index - 1, -1);
    } else if (key == LogicalKeyboardKey.home) {
      target = _nextInteractive(0, 1);
    } else if (key == LogicalKeyboardKey.end) {
      target = _nextInteractive(rows.length - 1, -1);
    } else {
      return KeyEventResult.ignored;
    }
    if (target == null || target == index) return KeyEventResult.ignored;
    final node = _nodeFor(rows[target])..requestFocus();
    final targetContext = node.context;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        alignmentPolicy: _policy(index, target),
      );
    }
    return KeyEventResult.handled;
  }

  ScrollPositionAlignmentPolicy _policy(int from, int to) => to > from
      ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
      : ScrollPositionAlignmentPolicy.keepVisibleAtStart;

  int? _nextInteractive(int start, int step) {
    final rows = widget.rows;
    for (var i = start; i >= 0 && i < rows.length; i += step) {
      if (_interactive(rows[i])) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final scheme = context.dsColors;
    final error = widget.error;
    final empty = error == null && !widget.loading && widget.rows.isEmpty;
    final status = error ?? (empty ? widget.empty : null);
    // Only selected rows of this page count; a selection kept from other
    // pages shows no bar here.
    final selected = widget.selected ?? const {};
    final selectedCount = widget.rows.where(selected.contains).length;
    final refreshing = widget.loading && widget.rows.isNotEmpty;
    final header = widget.header;
    final pagination = widget.pagination;
    final bulkLabel = widget.bulkLabel;

    return DsFiniteWidth(
      fallback: DsSize.tableDefaultWidth,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bounded = constraints.hasBoundedHeight;
          final viewport = _TableViewport<T>(
            table: widget,
            bounded: bounded,
            headerOnly: status != null,
            horizontal: _horizontal,
            vertical: _vertical,
            nodeFor: _nodeFor,
            allSelection: _allSelection(),
            isEnabled: _enabled,
            onToggle: _selectable ? _toggle : null,
            onToggleAll: _toggleAll,
            onNavigate: _navigate,
          );
          return ColoredBox(
            color: scheme.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing16,
              children: [
                ?header,
                if (bulkLabel != null && selectedCount > 0 && status == null)
                  DsTableBulkBar(
                    label: bulkLabel,
                    actions: widget.bulkActions,
                    onClear: () => widget.onSelectionChanged?.call({}),
                  ),
                if (refreshing && status == null)
                  SizedBox(
                    height: DsSpacing.spacing4,
                    child: DsProgress(
                      semanticLabel: context.designL10n.tableLoading,
                    ),
                  ),
                if (bounded && status == null)
                  Flexible(child: viewport)
                else
                  viewport,
                if (status != null && bounded)
                  Flexible(
                    child: SingleChildScrollView(
                      child: DsTableStatus(
                        message: status,
                        error: error != null,
                      ),
                    ),
                  )
                else if (status != null)
                  DsTableStatus(message: status, error: error != null),
                if (status == null) ?pagination,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The horizontal scroll viewport: the header row above the rows (or
/// skeleton rows), both as wide as the resolved columns. With a bounded
/// height the rows scroll vertically under the header row and the
/// vertical scrollbar sits at the viewport's edge.
class _TableViewport<T> extends StatelessWidget {
  const _TableViewport({
    required this.table,
    required this.bounded,
    required this.headerOnly,
    required this.horizontal,
    required this.vertical,
    required this.nodeFor,
    required this.allSelection,
    required this.isEnabled,
    required this.onToggle,
    required this.onToggleAll,
    required this.onNavigate,
  });

  final DsTable<T> table;
  final bool bounded;

  /// Empty and Error: only the header row.
  final bool headerOnly;
  final ScrollController horizontal;
  final ScrollController vertical;
  final FocusNode Function(T row) nodeFor;
  final DsCheckboxSelection allSelection;
  final bool Function(T row) isEnabled;
  final ValueChanged<T>? onToggle;
  final VoidCallback onToggleAll;
  final KeyEventResult Function(int index, KeyEvent event) onNavigate;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = context.designL10n;
      final onToggle = this.onToggle;
      final onRowTap = table.onRowTap;
      final selected = table.selected ?? const {};
      final layout = DsTableColumnsLayout.resolve(
        widths: [for (final column in table.columns) column.width],
        flexes: [for (final column in table.columns) column.flex],
        selection: onToggle != null,
        available: constraints.maxWidth,
      );
      final alignments = [for (final column in table.columns) column.alignment];

      final headerRow = DsTableHeaderRow(
        layout: layout,
        cells: [
          if (onToggle != null)
            DsTableSelectionCell(
              selection: allSelection,
              semanticLabel: l10n.tableSelectAll,
              enabled: !table.loading && table.rows.any(isEnabled),
              focusable: true,
              onChanged: (_) => onToggleAll(),
            ),
          for (var i = 0; i < table.columns.length; i++)
            DsTableHeaderCell(
              label: table.columns[i].label,
              width: layout.widths[i],
              alignment: table.columns[i].alignment,
              onSort: table.columns[i].onSort,
              ascending: table.sortColumnIndex == i
                  ? table.sortAscending
                  : null,
            ),
        ],
      );

      final rows = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headerOnly)
            const SizedBox.shrink()
          else if (table.loading && table.rows.isEmpty)
            Semantics(
              liveRegion: true,
              label: l10n.tableLoading,
              child: ExcludeSemantics(
                child: DsShimmer(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < table.loadingRowCount; i++)
                        DsTableSkeletonRow(layout: layout),
                    ],
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < table.rows.length; i++)
              DsTableRow(
                key: ObjectKey(table.rows[i]),
                layout: layout,
                alignments: alignments,
                focusNode: nodeFor(table.rows[i]),
                enabled: isEnabled(table.rows[i]),
                selected: selected.contains(table.rows[i]),
                onActivate: onRowTap == null
                    ? null
                    : () => onRowTap(table.rows[i]),
                onToggle: onToggle == null
                    ? null
                    : () => onToggle(table.rows[i]),
                onNavigate: (event) => onNavigate(i, event),
                selectionCell: onToggle == null
                    ? null
                    : DsTableSelectionCell(
                        selection: selected.contains(table.rows[i])
                            ? DsCheckboxSelection.checked
                            : DsCheckboxSelection.unchecked,
                        semanticLabel: l10n.tableSelectRow,
                        enabled: isEnabled(table.rows[i]),
                        onChanged: (_) => onToggle(table.rows[i]),
                      ),
                cells: [
                  for (final column in table.columns)
                    column.cellBuilder(context, table.rows[i]),
                ],
              ),
        ],
      );

      final content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerRow,
          if (bounded)
            Flexible(
              child: SingleChildScrollView(controller: vertical, child: rows),
            )
          else
            rows,
        ],
      );
      // Always visible, so a table wider than its viewport shows that it
      // scrolls instead of silently clipping its last column.
      final scroller = Scrollbar(
        controller: horizontal,
        thumbVisibility: true,
        trackVisibility: true,
        notificationPredicate: (notification) =>
            notification.depth == 0 &&
            notification.metrics.axis == Axis.horizontal,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: layout.width > constraints.maxWidth
                ? DsSpacing.spacing12
                : DsSpacing.spacing0,
          ),
          child: SingleChildScrollView(
            controller: horizontal,
            scrollDirection: Axis.horizontal,
            child: content,
          ),
        ),
      );
      if (!bounded) return scroller;
      return Scrollbar(
        controller: vertical,
        notificationPredicate: (notification) =>
            notification.depth == 1 &&
            notification.metrics.axis == Axis.vertical,
        child: scroller,
      );
    },
  );
}
