import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/common/lists/internal/ds_list_row_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListItem`: the desktop row of admin menus and lists.
///
/// At least 48 high, padding 8 · 12, gap 12, Corner/Medium; a 24 leading
/// icon, the label (wrapping) with an optional one-line description, an
/// optional badge and trailing icon. [selected] (Figma `Selection`) shows
/// [selectedIcon] and the label in `Primary`. The whole row calls [onTap];
/// without it the row is static. [enabled] false is
/// `Availability=Disabled`.
class DsListItem extends StatelessWidget {
  const DsListItem({
    required this.label,
    this.icon,
    this.selectedIcon,
    this.description,
    this.badge,
    this.trailingIcon,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    super.key,
  }) : assert(label != '', 'A list item needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Outline Icon`; null shows no leading icon.
  final DsIcons? icon;

  /// Figma `Filled Icon`, shown while [selected]; defaults to [icon].
  final DsIcons? selectedIcon;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Figma `Badge`; null is `Show Badge=false`.
  final DsBadge? badge;

  /// Figma `Trailing` (`Arrow Forward` in Figma); null is
  /// `Show Trailing=false`.
  final DsIcons? trailingIcon;

  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final description = this.description;
    final badge = this.badge;
    final trailingIcon = this.trailingIcon;
    final accent = selected ? scheme.primary : scheme.onSurfaceVariant;
    const gap = SizedBox(width: DsSpacing.spacing12);

    return DsListRowFrame(
      shape: DsShape.shapeMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing12,
        vertical: DsSpacing.spacing8,
      ),
      minHeight: DsSize.listItemCompact,
      stateLayer: selected ? scheme.primary : scheme.onSurface,
      focusRing: scheme.primary,
      onTap: onTap,
      enabled: enabled,
      // Only a selectable (tappable) row reports a selection state.
      selected: onTap == null ? null : selected,
      child: Row(
        children: [
          if (icon case final icon?) ...[
            DsIcon(selected ? selectedIcon ?? icon : icon, color: accent),
            gap,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: text.labelLarge?.copyWith(color: accent)),
                if (description != null) ...[
                  const SizedBox(height: DsSpacing.spacing4),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (badge != null && badge.isVisible) ...[gap, badge],
          if (trailingIcon != null) ...[
            gap,
            // Arrows point to the end: mirrored in RTL.
            Transform.flip(
              flipX:
                  Directionality.of(context) == TextDirection.rtl &&
                  (trailingIcon == DsIcons.arrowForward ||
                      trailingIcon == DsIcons.arrowBack),
              child: DsIcon(trailingIcon, color: scheme.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
