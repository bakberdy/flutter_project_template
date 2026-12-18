import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// `Product/Mobile/BottomNavigation`: the main navigation of the mobile app.
///
/// A floating bar on `Surface Container Lowest` (Elevation 2), 16 from the
/// screen edges and 16 above the bottom safe-area padding, 288 to 480 wide
/// and centred (below 320 the side margins shrink to keep 288; below 288 it
/// takes the whole width). The [destinations] are vertical
/// `Shared/NavigationItem`s sharing the row; the bar is 80 high.
///
/// Tapping a destination calls [onSelected] with its index, also for the
/// selected one (a screen can scroll to its top). [selectedIndex] null
/// selects nothing. A caller hides a section by leaving its destination out.
///
/// The row grows with large text up to
/// `DsSize.bottomNavigationMaxTextScale`: above it the labels and the badge
/// keep that size, so that the slots never collide. The 64 row is a minimum.
/// The bar floats over the content (the screen sets `Scaffold.extendBody`)
/// and takes no space and draws nothing while the keyboard is open. ← / →
/// move focus between the items (the way the arrow points), Tab visits each
/// one. Screen readers get a navigation group with buttons that report their
/// selected state; a badge's meaning joins its item's label.
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(
         destinations.length >= 1 && destinations.length <= 5,
         'The bottom navigation has 1 to 5 destinations',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex must point to a destination',
       );

  final List<DsNavigationDestination> destinations;

  /// Null selects nothing.
  final int? selectedIndex;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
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
              return Center(
                heightFactor: 1,
                child: SizedBox(
                  width: width,
                  child: DsArrowFocusGroup(
                    axis: Axis.horizontal,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(DsShape.extraLarge),
                          ),
                        ),
                        color: context.dsColors.surfaceContainerLowest,
                        shadows: context.dsElevations.level2,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(DsSpacing.spacing8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: DsSize.bottomNavigationItemsHeight,
                          ),
                          child: Row(
                            children: [
                              for (var i = 0; i < destinations.length; i++)
                                Expanded(
                                  child: DsNavigationItem(
                                    label: destinations[i].label,
                                    icon: destinations[i].icon,
                                    selectedIcon: destinations[i].selectedIcon,
                                    selected: i == selectedIndex,
                                    badge: destinations[i].badge,
                                    onPressed: destinations[i].enabled
                                        ? () => onSelected(i)
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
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
