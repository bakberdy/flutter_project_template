import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Inset` of `Shared/Divider`.
enum DsDividerInset {
  none,

  /// 16 on the leading side (left in LTR, right in RTL).
  start,

  /// 16 on both sides.
  both,
}

/// `Shared/Divider`: a 1 dp `Outline Variant` line that fills the width
/// its parent gives (64 where the width is unbounded).
///
/// Decorative: it is hidden from screen readers and never focusable.
class DsDivider extends StatelessWidget {
  const DsDivider({this.inset = DsDividerInset.none, super.key});

  final DsDividerInset inset;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset == DsDividerInset.none ? 0 : DsSpacing.spacing16,
        end: inset == DsDividerInset.both ? DsSpacing.spacing16 : 0,
      ),
      child: DsFiniteWidth(
        fallback: DsSize.dividerMinWidth,
        child: SizedBox(
          width: double.infinity,
          height: DsSize.strokeDefault,
          child: ColoredBox(color: context.dsColors.outlineVariant),
        ),
      ),
    ),
  );
}
