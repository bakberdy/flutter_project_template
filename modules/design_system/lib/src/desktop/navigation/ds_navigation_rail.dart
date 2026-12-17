import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_fab.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/navigation/ds_arrow_focus_group.dart';
import 'package:design_system/src/common/navigation/ds_navigation_destination.dart';
import 'package:design_system/src/common/navigation/ds_navigation_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Alignment` of `Desktop/NavigationRail`.
enum DsNavigationRailAlignment {
  /// Destinations follow the header at the top.
  top,

  /// Destinations are centred in the height left under the header.
  center,
}

/// `Desktop/NavigationRail`: the main navigation for Medium widths
/// (600–839) and a collapsed desktop layout.
///
/// A column 80 wide on `Surface` with a 1 dp `Outline Variant` line on its
/// end edge, padding 12 at the top and 24 at the bottom: an optional
/// header (menu button when [onMenuPressed] is given — Figma `Show Menu`;
/// [fabLabel] — `Show FAB`; gap 4, 24 above the destinations) and the
/// [destinations] as vertical `Shared/NavigationItem`s 12 apart — three or
/// four, as Figma shows (`Show Item 4`); more sections belong in the menu
/// the caller opens from [onMenuPressed]. [fabLabel] and [onFabPressed] add
/// the Regular `Add` FAB.
/// Tapping a destination calls [onSelected] with its index; exactly one
/// destination is [selectedIndex] (null: none, for a page outside the
/// sections). The whole rail scrolls when the height is short. ↑ / ↓ move
/// focus between the items, Tab visits each one. Screen readers get a
/// navigation group named [semanticLabel] (default: the design-system
/// "Navigation").
class DsNavigationRail extends StatelessWidget {
  const DsNavigationRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.alignment = DsNavigationRailAlignment.top,
    this.onMenuPressed,
    this.fabLabel,
    this.onFabPressed,
    this.semanticLabel,
    super.key,
  }) : assert(
         destinations.length >= 3 && destinations.length <= 4,
         'A navigation rail has 3 or 4 destinations (Figma)',
       ),
       assert(
         (fabLabel == null) == (onFabPressed == null),
         'The FAB needs both its label and its callback',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex must point to a destination',
       );

  /// Figma `Item 1…4` (`Show Item 4`).
  final List<DsNavigationDestination> destinations;

  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final DsNavigationRailAlignment alignment;

  /// Figma `Show Menu`: the caller opens its menu or drawer.
  final VoidCallback? onMenuPressed;

  /// Figma `Show FAB`: the accessible name of the Regular `Shared/FAB`
  /// with `Add` (for example «Создать встречу»); null hides the FAB.
  final String? fabLabel;

  final VoidCallback? onFabPressed;

  /// Accessible name of the navigation group; null uses the
  /// design-system "Navigation".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final onMenuPressed = this.onMenuPressed;
    final fabLabel = this.fabLabel;
    final onFabPressed = this.onFabPressed;
    final hasFab = fabLabel != null && onFabPressed != null;
    final hasHeader = onMenuPressed != null || hasFab;
    final items = DsArrowFocusGroup(
      axis: Axis.vertical,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing12,
        children: [
          for (var i = 0; i < destinations.length; i++)
            DsNavigationItem(
              label: destinations[i].label,
              icon: destinations[i].icon,
              selectedIcon: destinations[i].selectedIcon,
              selected: i == selectedIndex,
              badge: destinations[i].badge,
              layout: DsNavigationItemLayout.vertical,
              onPressed: destinations[i].enabled ? () => onSelected(i) : null,
            ),
        ],
      ),
    );
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? context.designL10n.navigationLabel,
      child: Container(
        width: DsSize.navigationRail,
        padding: const EdgeInsets.only(
          top: DsSpacing.spacing12,
          bottom: DsSpacing.spacing24,
        ),
        color: scheme.surface,
        // Painted over the edge so it takes no layout room (as in Figma).
        foregroundDecoration: BoxDecoration(
          border: BorderDirectional(
            // Width 1: Figma stroke (DsSize.strokeDefault).
            end: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final column = Column(
              children: [
                if (hasHeader)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: DsSpacing.spacing24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: DsSpacing.spacing4,
                      children: [
                        if (onMenuPressed != null)
                          DsIconButton(
                            icon: DsIcons.menu,
                            type: DsButtonType.text,
                            semanticLabel:
                                context.designL10n.navigationRailMenu,
                            onPressed: onMenuPressed,
                          ),
                        if (hasFab)
                          DsFab(
                            icon: DsIcons.add,
                            label: fabLabel,
                            onPressed: onFabPressed,
                          ),
                      ],
                    ),
                  ),
                if (constraints.hasBoundedHeight)
                  Expanded(
                    child: Align(
                      alignment: alignment == DsNavigationRailAlignment.center
                          ? Alignment.center
                          : Alignment.topCenter,
                      child: items,
                    ),
                  )
                else
                  items,
              ],
            );
            if (!constraints.hasBoundedHeight) return column;
            // Fills the height when it fits, scrolls as a whole when not.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(child: column),
              ),
            );
          },
        ),
      ),
    );
  }
}
