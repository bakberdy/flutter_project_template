import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/common/navigation/internal/ds_vertical_navigation_item.dart';
import 'package:design_system/src/desktop/overlays/ds_tooltip.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/NavigationItem`.
enum DsNavigationItemLayout {
  /// Icon above the label: navigation rail and mobile bottom navigation.
  vertical,

  /// Icon beside the label: desktop sidebar and drawer.
  horizontal,
}

/// `Shared/NavigationItem`: one destination of a navigation shell.
///
/// The selected item swaps [icon] (Figma `Outline Icon`) for
/// [selectedIcon] (`Filled Icon`). Horizontal: at least 48 high,
/// Corner/Medium, padding 8 · 12, icon 24, gap 12, label `label/large`
/// filling the row and a badge slot at the end; selected on
/// `Secondary Container`; without a width bound it takes the Figma 232.
/// Vertical: a 56 × 32 indicator holding the icon
/// and the badge, with the `label/medium` label below; the whole slot (at
/// least 80 wide) is the hit area. [onPressed] null is
/// `Availability=Disabled`. Screen readers get a button with the selected
/// state; the badge's meaning joins the label.
///
/// A horizontal item with [showLabel] false is the icon-only item of the
/// compact `Product/Desktop/Sidebar` (padding 8 · 12, icon centred): the
/// label becomes its tooltip and accessible name, and a visible badge is
/// drawn at the icon's top end.
class DsNavigationItem extends StatelessWidget {
  const DsNavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onPressed,
    this.layout = DsNavigationItemLayout.horizontal,
    this.badge,
    this.focusNode,
    this.showLabel = true,
    this.leading,
    super.key,
  }) : assert(label != '', 'A navigation item needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Outline Icon`, shown while not selected.
  final DsIcons icon;

  /// Figma `Filled Icon`, shown while selected.
  final DsIcons selectedIcon;

  /// Figma `Selection`.
  final bool selected;

  final VoidCallback? onPressed;

  final DsNavigationItemLayout layout;

  /// Figma `Show Badge`: Figma draws a count on horizontal items and a dot
  /// on vertical ones.
  final DsBadge? badge;

  final FocusNode? focusNode;

  /// False draws a horizontal item with the icon only (compact sidebar);
  /// ignored by the vertical layout.
  final bool showLabel;

  /// Replaces the icon of a horizontal item, for example the user's avatar
  /// (`DsAvatar` small) in an account row; it is left out of semantics,
  /// the label names the item. Ignored by the vertical layout.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    if (layout == DsNavigationItemLayout.vertical) {
      return DsVerticalNavigationItem(
        label: label,
        icon: selected ? selectedIcon : icon,
        selected: selected,
        onPressed: onPressed,
        badge: this.badge,
        focusNode: focusNode,
      );
    }
    final scheme = context.dsColors;
    final enabled = onPressed != null;
    final base = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final content = enabled
        ? base
        : base.withValues(alpha: DsState.disabledContent);
    final badge = this.badge;
    final leading = this.leading;
    final glyph = leading == null
        ? DsIcon(selected ? selectedIcon : icon)
        : ExcludeSemantics(child: leading);
    final style = DsActionStyle(
      background: selected ? scheme.secondaryContainer : null,
      content: content,
      stateLayer: selected ? scheme.primary : scheme.onSurface,
      focusRing: scheme.primary,
    );
    if (!showLabel) {
      final badgeLabel = DsVerticalNavigationItem.badgeSemanticLabel(badge);
      return DsTooltip(
        message: label,
        // The frame's accessible name is the label already.
        excludeFromSemantics: true,
        child: DsActionFrame(
          style: style,
          shape: DsShape.shapeMedium,
          enabled: enabled,
          onTap: onPressed,
          selected: selected,
          focusNode: focusNode,
          semanticLabel: badgeLabel == null ? label : '$label\n$badgeLabel',
          minSize: const Size(DsSize.buttonMedium, DsSize.buttonMedium),
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing12,
            vertical: DsSpacing.spacing8,
          ),
          // The label and the badge's meaning are the frame's name.
          child: ExcludeSemantics(
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  glyph,
                  if (badge != null && badge.isVisible)
                    PositionedDirectional(
                      top: DsSpacing.spacing0,
                      end: DsSpacing.spacing0,
                      child: Opacity(
                        opacity: enabled
                            ? DsState.opaque
                            : DsState.disabledContent,
                        child: badge,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return DsFiniteWidth(
      fallback: DsSize.navigationItemDefaultWidth,
      child: DsActionFrame(
        style: style,
        shape: DsShape.shapeMedium,
        enabled: enabled,
        onTap: onPressed,
        selected: selected,
        focusNode: focusNode,
        minSize: const Size(0, DsSize.buttonMedium),
        padding: const EdgeInsetsDirectional.fromSTEB(
          DsSpacing.spacing12,
          DsSpacing.spacing8,
          DsSize.navigationItemBadgeInset,
          DsSpacing.spacing8,
        ),
        child: Row(
          children: [
            glyph,
            const SizedBox(width: DsSpacing.spacing12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.dsText.labelLarge?.copyWith(color: content),
              ),
            ),
            // Figma keeps the label 40 from the end; the badge sits 12 from
            // the end, so a wider count takes room from the label.
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth:
                    DsSize.navigationItemEndInset -
                    DsSize.navigationItemBadgeInset,
              ),
              child: badge == null || !badge.isVisible
                  ? null
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: DsSpacing.spacing12,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        widthFactor: 1,
                        child: Opacity(
                          opacity: enabled
                              ? DsState.opaque
                              : DsState.disabledContent,
                          child: badge,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
