import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/features/shell/presentation/widgets/mobile/internal/bottom_navigation_shape.dart';

/// `Product/Mobile/BottomNavigation`: the main navigation of the mobile
/// app and the mobile web (BRQ-01 R18: Feed · My events · ⊕ ·
/// Notifications · Profile).
///
/// A floating bar on `Surface Container Lowest` (Elevation 2), 16 from the
/// screen edges and 16 above the bottom safe-area padding, 288 to 480 wide
/// and centred (below 320 the side margins shrink to keep 288; below 288
/// it takes the whole width and drops the bump when it no longer fits).
/// The [destinations] are vertical `Shared/NavigationItem`s. With
/// [createLabel] and [onCreate] (given together) the raised ⊕
/// (`DsCreateDestination`) sits in a bump over a 72 wide centre slot,
/// the first half of the destinations (rounded up) sharing the start half
/// of the row and the rest the end half, and the bar is 108 high;
/// otherwise the destinations share the row and the bar is 80 high.
///
/// Tapping a destination calls [onSelected] with its index, also for the
/// selected one (a screen can scroll to its top); ⊕ calls [onCreate] and is
/// never selected. [selectedIndex] null selects nothing. A caller hides a
/// section by leaving its destination out.
///
/// The row grows with large text up to
/// `DsSize.bottomNavigationMaxTextScale`: above it the labels, the badge
/// and ⊕ keep that size, so that five slots never collide. The 64 row is a
/// minimum. The bar floats over the content (the screen sets
/// `Scaffold.extendBody`) and takes no space and draws nothing while the
/// keyboard is open. ← / → move focus between the items (the way the
/// arrow points), Tab visits each one. Screen readers get a navigation
/// group named «Основная навигация» with buttons that report their
/// selected state; a badge's meaning joins its item's label.
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.createLabel,
    this.onCreate,
    super.key,
  }) : assert(
         destinations.length >= 1 && destinations.length <= 4,
         'The bottom navigation has 1 to 4 destinations',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex must point to a destination',
       ),
       assert(
         (createLabel == null) == (onCreate == null),
         'The create action needs both its label and its callback',
       ),
       assert(createLabel != '', 'The create action needs a label');

  /// Figma items Feed / MyEvents / Notifications / Profile.
  final List<DsNavigationDestination> destinations;

  /// Figma `Active`; null selects nothing.
  final int? selectedIndex;

  final ValueChanged<int> onSelected;

  /// Label of the raised ⊕ (Figma «Создать»), also its accessible name.
  final String? createLabel;

  /// Opens event creation (or the auth wall for a guest, BRQ-01 A27).
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final createLabel = this.createLabel;
    final onCreate = this.onCreate;
    final withCreate = createLabel != null && onCreate != null;
    final bottom = MediaQuery.paddingOf(context).bottom + DsSpacing.spacing16;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: DsSize.bottomNavigationMaxTextScale,
      child: Semantics(
        role: SemanticsRole.navigation,
        container: true,
        explicitChildNodes: true,
        label: context.l10n.shellMainNavigation,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available = constraints.maxWidth;
              // 16 margins while the bar keeps its 288 minimum, then less.
              final width = math.min(
                DsSize.bottomNavigationMaxWidth,
                math.max(
                  math.min(available, DsSize.bottomNavigationMinWidth),
                  available - 2 * DsSpacing.spacing16,
                ),
              );
              final bump =
                  withCreate && width >= BottomNavigationShape.minBumpWidth;
              return Center(
                heightFactor: 1,
                child: SizedBox(
                  width: width,
                  child: DsArrowFocusGroup(
                    axis: Axis.horizontal,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              shape: BottomNavigationShape(bump: bump),
                              color: context.dsColors.surfaceContainerLowest,
                              shadows: context.dsElevations.level2,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top:
                                (bump ? BottomNavigationShape.rise : 0) +
                                DsSpacing.spacing8,
                            bottom: DsSpacing.spacing8,
                            left: DsSpacing.spacing8,
                            right: DsSpacing.spacing8,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: DsSize.bottomNavigationItemsHeight,
                            ),
                            child: _Items(
                              destinations: destinations,
                              selectedIndex: selectedIndex,
                              onSelected: onSelected,
                              centreSlot: withCreate,
                            ),
                          ),
                        ),
                        if (withCreate)
                          Positioned(
                            top: bump
                                ? DsSize.bottomNavigationCreateTop
                                : DsSpacing.spacing0,
                            left: DsSpacing.spacing0,
                            right: DsSpacing.spacing0,
                            child: Center(
                              child: SizedBox(
                                width: DsSize.bottomNavigationCreateSlot,
                                child: DsCreateDestination(
                                  label: createLabel,
                                  onPressed: onCreate,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The row of destinations: equal shares, or with [centreSlot] two equal
/// halves around the 72 wide slot of ⊕ (the first half of the
/// destinations, rounded up, in the start half).
class _Items extends StatelessWidget {
  const _Items({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.centreSlot,
  });

  final List<DsNavigationDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final bool centreSlot;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < destinations.length; i++)
        Expanded(
          child: DsNavigationItem(
            label: destinations[i].label,
            icon: destinations[i].icon,
            selectedIcon: destinations[i].selectedIcon,
            selected: i == selectedIndex,
            badge: destinations[i].badge,
            layout: DsNavigationItemLayout.vertical,
            onPressed: destinations[i].enabled ? () => onSelected(i) : null,
          ),
        ),
    ];
    if (!centreSlot) return Row(children: items);
    final before = (destinations.length + 1) ~/ 2;
    return Row(
      children: [
        Expanded(child: Row(children: items.sublist(0, before))),
        const SizedBox(width: DsSize.bottomNavigationCreateSlot),
        Expanded(child: Row(children: items.sublist(before))),
      ],
    );
  }
}
