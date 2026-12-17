import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:flutter/foundation.dart';

/// The resolved column widths of one `DsTable` width, shared by the
/// header row, the data rows and the skeleton rows so they line up.
@immutable
class DsTableColumnsLayout {
  const DsTableColumnsLayout._(this.selection, this.widths, this.width);

  /// Resolves the widths of columns with the given [widths] and [flexes]
  /// (null: fixed) in [available] width; [selection] adds the 56 selection
  /// column first. Flex columns share the space left over; when the
  /// columns are wider than [available], [width] is their sum and the
  /// table scrolls.
  factory DsTableColumnsLayout.resolve({
    required List<double> widths,
    required List<int?> flexes,
    required bool selection,
    required double available,
  }) {
    assert(widths.length == flexes.length, 'One flex per column');
    final selectionWidth = selection ? DsSize.tableSelectionColumn : 0.0;
    final fixed = widths.fold<double>(selectionWidth, (sum, w) => sum + w);
    final flexSum = flexes.fold<int>(0, (sum, f) => sum + (f ?? 0));
    final extra = available.isFinite && available > fixed
        ? available - fixed
        : 0.0;
    final resolved = [
      for (var i = 0; i < widths.length; i++)
        widths[i] + (flexSum == 0 ? 0 : extra * (flexes[i] ?? 0) / flexSum),
    ];
    final sum = resolved.fold<double>(selectionWidth, (s, w) => s + w);
    // Rounding of the flex shares must not make the rows a fraction wider
    // than the table (which would scroll by that fraction).
    final fits = available.isFinite && available + _epsilon >= sum;
    final width = fits ? available : sum;
    return DsTableColumnsLayout._(selection, resolved, width);
  }

  static const double _epsilon = 0.01;

  /// Whether the selection column comes first.
  final bool selection;

  /// Width of each data column.
  final List<double> widths;

  /// Width of the rows: the table width, or the columns' sum when larger.
  final double width;
}
