import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The container shared by `Shared/Chip/*` (Global Rules 10.11.2026): min
/// height 32, hugs its one-line label, padding 4 · 12 (8 on an icon side),
/// gap 4, Corner/Full. The touch target is 48 × 48 around the visual chip
/// without growing it.
class DsChipFrame extends StatelessWidget {
  const DsChipFrame({
    required this.style,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.leading,
    this.trailing,
    this.selected,
    this.inMutuallyExclusiveGroup = false,
    this.expanded,
    this.focusNode,
    this.semanticLabel,
    super.key,
  });

  final DsActionStyle style;

  /// Figma `Label`, ellipsized on one line.
  final String label;

  /// Figma `Availability`.
  final bool enabled;
  final VoidCallback? onTap;

  /// A 16 glyph before the label.
  final Widget? leading;

  /// A 16 glyph or target after the label.
  final Widget? trailing;

  /// Selection announced by screen readers; null for action chips.
  final bool? selected;
  final bool inMutuallyExclusiveGroup;

  /// Whether the list the chip opens is showing; null when it opens none.
  final bool? expanded;
  final FocusNode? focusNode;

  /// What a screen reader says instead of [label], for a short code such
  /// as `S1`; null reads [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    return DsActionFrame(
      style: style,
      shape: DsShape.shapeFull,
      enabled: enabled,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      expanded: expanded,
      focusNode: focusNode,
      minSize: const Size(0, DsSize.chip),
      // The remove glyph's 48 × 48 semantics area reaches past the chip.
      clipContent: trailing == null,
      padding: EdgeInsetsDirectional.fromSTEB(
        leading == null ? DsSpacing.spacing12 : DsSpacing.spacing8,
        DsSpacing.spacing4,
        trailing == null ? DsSpacing.spacing12 : DsSpacing.spacing8,
        DsSpacing.spacing4,
      ).resolve(Directionality.of(context)),
      child: IconTheme.merge(
        data: const IconThemeData(size: DsSize.iconSmall),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: DsSpacing.spacing4),
            ],
            Flexible(
              child: Text(
                label,
                semanticsLabel: semanticLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.dsText.labelLarge?.copyWith(
                  color: style.content,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: DsSpacing.spacing4),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}
