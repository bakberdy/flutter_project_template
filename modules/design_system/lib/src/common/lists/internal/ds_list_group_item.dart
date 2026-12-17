import 'package:design_system/src/common/lists/ds_grouped_row.dart';
import 'package:design_system/src/common/lists/internal/ds_list_group_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Row [index] of [count] in a group: the divider above it (none above the
/// first) and the row in its corner scope.
class DsListGroupItem extends StatelessWidget {
  const DsListGroupItem({
    required this.index,
    required this.count,
    required this.child,
    this.rounded = false,
    super.key,
  });

  final int index;
  final int count;
  final Widget child;

  /// The group has Corner/Extra-large corners.
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(DsShape.large);
    const roundedCorner = Radius.circular(DsShape.extraLarge);
    final radius = rounded ? roundedCorner : corner;
    final row = DsListGroupScope(
      radius: BorderRadius.vertical(
        top: index == 0 ? radius : Radius.zero,
        bottom: index == count - 1 ? radius : Radius.zero,
      ),
      child: child,
    );
    if (index == 0) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Divider(below: child),
        row,
      ],
    );
  }
}

/// `Divider N`: 1 dp `Outline Variant`, 16 from the end and, from the
/// start, where the text of the row [below] begins.
class _Divider extends StatelessWidget {
  const _Divider({required this.below});

  final Widget below;

  @override
  Widget build(BuildContext context) {
    final leading = switch (below) {
      DsGroupedRow(:final hasLeading) => hasLeading,
      _ => false,
    };
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: leading
            ? DsSpacing.spacing16 + DsSize.settingsLeading + DsSpacing.spacing12
            : DsSpacing.spacing16,
        end: DsSpacing.spacing16,
      ),
      child: SizedBox(
        height: DsSize.strokeDefault,
        child: ColoredBox(color: context.dsColors.outlineVariant),
      ),
    );
  }
}
