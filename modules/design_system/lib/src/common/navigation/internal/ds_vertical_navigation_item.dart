import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_states.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/NavigationItem` with `Layout=Vertical`: a column (padding 4 · 0,
/// gap 4) of the 56 × 32 `Indicator` and the `label/medium` label.
///
/// Built on [DsActionFrame] with delegated states: the whole slot (at
/// least 80 × 48) takes taps, keyboard activation and focus, while the
/// state layer and the 2 dp `Primary` focus ring are drawn on the
/// indicator. Selected: icon `On Secondary Container`, label `On Surface`,
/// state layer `On Secondary Container`, no indicator fill (Figma).
/// Unselected: icon and label `On Surface Variant`, state layer `On
/// Surface`. Disabled content at 38 %. The badge's meaning is announced
/// after the label. A label of several words wraps to two lines; one word is
/// never broken, it shrinks to the width of the slot.
class DsVerticalNavigationItem extends StatelessWidget {
  const DsVerticalNavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
    required this.badge,
    required this.focusNode,
    super.key,
  });

  final String label;

  /// The icon to show: outline or filled, chosen by the caller.
  final DsIcons icon;

  final bool selected;
  final VoidCallback? onPressed;
  final DsBadge? badge;
  final FocusNode? focusNode;

  /// What a visible [badge] adds to the parent's accessible label: its
  /// `semanticLabel`, or the count text of a count badge.
  static String? badgeSemanticLabel(DsBadge? badge) {
    if (badge == null || !badge.isVisible) return null;
    return badge.semanticLabel ??
        (badge.type == DsBadgeType.count
            ? DsBadge.countText(badge.count)
            : null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final enabled = onPressed != null;
    Color dim(Color color) =>
        enabled ? color : color.withValues(alpha: DsState.disabledContent);
    final labelColor = dim(
      selected ? scheme.onSurface : scheme.onSurfaceVariant,
    );
    final badgeLabel = badgeSemanticLabel(badge);
    return DsActionFrame(
      style: DsActionStyle(
        content: labelColor,
        stateLayer: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: DsShape.shapeNone,
      enabled: enabled,
      onTap: onPressed,
      selected: selected,
      focusNode: focusNode,
      delegateStates: true,
      minSize: const Size(
        DsSize.navigationItemMinWidth,
        DsSize.touchTargetMobile,
      ),
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.spacing4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The badge's meaning follows the label (see below).
          ExcludeSemantics(
            child: _Indicator(
              icon: icon,
              iconColor: dim(
                selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
              badge: badge,
            ),
          ),
          const SizedBox(height: DsSpacing.spacing4),
          // Keeps the labels of neighbouring slots apart.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpacing.spacing2,
            ),
            child: _Label(label: label, color: labelColor),
          ),
          if (badgeLabel != null)
            Semantics(label: badgeLabel, child: const SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// The `label/medium` label: up to two lines between words. A single word
/// stays on one line and shrinks when the slot is too narrow for it, in the
/// height of a full line so that the icons of a row stay level.
class _Label extends StatelessWidget {
  const _Label({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = context.dsText.labelMedium?.copyWith(color: color);
    if (label.trim().contains(' ')) {
      return Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: style,
      );
    }
    final fontSize = style?.fontSize;
    final lineHeight = style?.height;
    return SizedBox(
      height: fontSize == null || lineHeight == null
          ? null
          : MediaQuery.textScalerOf(context).scale(fontSize) * lineHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, style: style),
      ),
    );
  }
}

/// Figma `Indicator`: 56 × 32, Corner/Full, with the state layer and focus
/// ring of the enclosing frame, the icon and the dot badge at (34, 4).
class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.icon,
    required this.iconColor,
    required this.badge,
  });

  final DsIcons icon;
  final Color iconColor;
  final DsBadge? badge;

  @override
  Widget build(BuildContext context) {
    final states = DsActionStates.maybeOf(context);
    final ring = states?.focusRing;
    final badge = this.badge;
    return SizedBox(
      width: DsSize.navigationIndicatorWidth,
      height: DsSize.navigationIndicatorHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: DsShape.shapeFull.copyWith(
                  side: ring ?? BorderSide.none,
                ),
                color: states?.stateLayer,
              ),
            ),
          ),
          Center(child: DsIcon(icon, color: iconColor)),
          if (badge != null && badge.isVisible)
            PositionedDirectional(
              start: DsSize.navigationBadgeOffsetX,
              top: DsSize.navigationBadgeOffsetY,
              child: badge,
            ),
        ],
      ),
    );
  }
}
