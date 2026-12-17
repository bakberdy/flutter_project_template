import 'dart:math' as math;

import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/inputs/internal/ds_filter_scope.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/FilterRow`: the filters of an admin page or of a `DsTable`
/// (`DsTableHeader` lays its filters out with it).
///
/// Starts at the left edge, gap 12, bottom-aligned. Every select and date
/// field in the row has its label above and the same 48 height, and a
/// `DsSegmentedControl` is 48 high too; wrap a control without a label
/// in `DsFilterField`.
/// - [search] fills what the row has left and keeps at least 280.
/// - [filters] are 256 to 288 wide each: four fit in one row of the 1440
///   page, and they wrap when they do not fit.
/// - [toggles] (a `DsCheckbox`) hug their label.
/// - [action] (Figma Additional filters) comes last.
///
/// With a [search] that does not fit in one row with the rest (or below
/// 840), the search and the [action] share the first row and the filters go
/// under them.
class DsFilterRow extends StatelessWidget {
  const DsFilterRow({
    this.search,
    this.filters = const [],
    this.toggles = const [],
    this.action,
    super.key,
  });

  final Widget? search;
  final List<Widget> filters;
  final List<Widget> toggles;
  final Widget? action;

  static const double _gap = DsSpacing.spacing12;

  @override
  Widget build(BuildContext context) => DsFilterScope(
    child: DsFiniteWidth(
      fallback: DsSize.tableDefaultWidth,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final search = this.search;
          final action = this.action;
          if (search == null) {
            return _WrappingFilters(
              width: width,
              filters: filters,
              toggles: toggles,
              action: action,
            );
          }
          final oneRowWidth =
              DsSize.fieldMinWidth +
              filters.length * (DsSize.tableFilterWidth + _gap) +
              (action == null ? 0 : _gap + DsSize.tableHeaderActionReserve);
          if (width >= DsSize.breakpointExpanded && width >= oneRowWidth) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: _gap,
              children: [
                Expanded(child: search),
                for (final filter in filters)
                  SizedBox(width: DsSize.tableFilterWidth, child: filter),
                // IntrinsicWidth hugs the label of a control that fills its
                // parent; Flexible caps it at what the row has left, where
                // a long label wraps.
                for (final toggle in toggles)
                  Flexible(child: IntrinsicWidth(child: toggle)),
                ?action,
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: _gap,
                children: [
                  Expanded(child: search),
                  ?action,
                ],
              ),
              if (filters.isNotEmpty || toggles.isNotEmpty)
                _WrappingFilters(
                  width: width,
                  filters: filters,
                  toggles: toggles,
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// The filters from the start edge, as many per line as fit at their 256
/// minimum and never wider than 288, then the toggles and the action.
class _WrappingFilters extends StatelessWidget {
  const _WrappingFilters({
    required this.width,
    required this.filters,
    required this.toggles,
    this.action,
  });

  final double width;
  final List<Widget> filters;
  final List<Widget> toggles;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    const gap = DsFilterRow._gap;
    final action = this.action;
    final fit = ((width + gap) / (DsSize.tableFilterMinWidth + gap)).floor();
    final perLine = fit.clamp(1, math.max(1, filters.length));
    final filterWidth = math.min(
      DsSize.tableFilterWidth,
      (width - gap * (perLine - 1)) / perLine,
    );
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        for (final filter in filters)
          SizedBox(width: filterWidth, child: filter),
        for (final toggle in toggles) IntrinsicWidth(child: toggle),
        if (action != null) IntrinsicWidth(child: action),
      ],
    );
  }
}
