import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/common/navigation/ds_tab.dart';
import 'package:design_system/src/common/navigation/ds_tabs.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Tabs/Item` (Primary) and `Shared/Tabs/Filled/Item` (Filled):
/// icon, label and badge in a 48 high row with the Figma state layer,
/// focus ring and, for a selected Primary tab, the 2 dp bottom indicator.
///
/// [hug] sizes the tab to its content (Scrollable layout); otherwise it
/// fills the width it gets and ellipsizes the label, drops the icon when
/// the label would get less than `DsSize.tabLabelMinWidth`, and when
/// even the label and a full badge do not fit (five tabs with badges at
/// 320) lets them share the room with the badge clipped. The badge's
/// meaning joins the tab's accessible label.
///
/// [navigation] draws the same item as a navigation link
/// (`DsNavigationTab`): link semantics with the selected state
/// (`aria-current` on the web) instead of a tab of a tab bar.
class DsTabItem extends StatelessWidget {
  const DsTabItem({
    required this.tab,
    required this.appearance,
    required this.selected,
    required this.enabled,
    required this.hug,
    required this.focusNode,
    required this.onTap,
    this.navigation = false,
    super.key,
  });

  final DsTab tab;
  final DsTabsAppearance appearance;
  final bool selected;
  final bool enabled;
  final bool hug;
  final FocusNode? focusNode;
  final VoidCallback onTap;
  final bool navigation;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final filled = appearance == DsTabsAppearance.filled;
    final DsActionStyle style;
    if (filled) {
      final base = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
      style = DsActionStyle(
        background: selected ? scheme.primary : null,
        content: enabled
            ? base
            : base.withValues(alpha: DsState.disabledContent),
        stateLayer: selected ? scheme.onPrimary : scheme.onSurface,
        focusRing: selected ? scheme.onPrimary : scheme.primary,
      );
    } else {
      final base = selected ? scheme.primary : scheme.onSurfaceVariant;
      style = DsActionStyle(
        content: enabled
            ? base
            : scheme.onSurface.withValues(alpha: DsState.disabledContent),
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      );
    }
    final icon = tab.icon;
    final badge = tab.badge;
    final label = Text(
      tab.label,
      maxLines: 1,
      overflow: hug ? null : TextOverflow.ellipsis,
      softWrap: !hug,
      textAlign: TextAlign.center,
      style: context.dsText.labelLarge?.copyWith(color: style.content),
    );
    final frame = DsActionFrame(
      style: style,
      shape: filled ? DsShape.shapeSmall : DsShape.shapeNone,
      enabled: enabled,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: !navigation,
      isLink: navigation,
      focusNode: focusNode,
      role: navigation ? SemanticsRole.none : SemanticsRole.tab,
      minSize: const Size(0, DsSize.buttonMedium),
      padding: EdgeInsets.symmetric(
        horizontal: filled ? DsSpacing.spacing8 : DsSpacing.spacing16,
        vertical: DsSpacing.spacing12,
      ),
      child: _TabContent(
        icon: icon,
        label: label,
        badge: badge != null && badge.isVisible ? badge : null,
        hug: hug,
      ),
    );
    if (filled || !selected) return frame;
    final indicator = scheme.primary;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        frame,
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: DsSize.tabIndicator,
          child: IgnorePointer(
            child: ColoredBox(
              color: enabled
                  ? indicator
                  : indicator.withValues(alpha: DsState.disabledContent),
            ),
          ),
        ),
      ],
    );
  }
}

/// Icon, label and badge of one tab, gap 8.
class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.icon,
    required this.label,
    required this.badge,
    required this.hug,
  });

  final DsIcons? icon;
  final Widget label;
  final DsBadge? badge;
  final bool hug;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final badge = this.badge;
    if (hug) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            DsIcon(icon),
            const SizedBox(width: DsSpacing.spacing8),
          ],
          label,
          if (badge != null) ...[
            const SizedBox(width: DsSpacing.spacing8),
            badge,
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final badgeRoom = badge == null
            ? 0
            : DsSpacing.spacing8 + DsSize.tabBadgeMaxWidth;
        final showIcon =
            icon != null &&
            width >=
                DsSize.icon +
                    DsSpacing.spacing8 +
                    DsSize.tabLabelMinWidth +
                    badgeRoom;
        // Too narrow for the label and a full badge: label and badge share
        // the room and the badge is clipped rather than overflowing.
        final tight =
            badge != null && width < DsSize.tabLabelMinWidth + badgeRoom;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showIcon) ...[
              DsIcon(icon),
              const SizedBox(width: DsSpacing.spacing8),
            ],
            Flexible(child: label),
            if (badge != null) ...[
              const SizedBox(width: DsSpacing.spacing8),
              if (tight)
                Flexible(
                  child: ConstraintsTransformBox(
                    constraintsTransform:
                        ConstraintsTransformBox.widthUnconstrained,
                    alignment: AlignmentDirectional.centerStart,
                    clipBehavior: Clip.hardEdge,
                    child: badge,
                  ),
                )
              else
                badge,
            ],
          ],
        );
      },
    );
  }
}
