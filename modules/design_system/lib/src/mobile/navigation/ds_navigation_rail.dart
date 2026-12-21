import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/navigation/ds_arrow_focus_group.dart';
import 'package:design_system/src/common/navigation/ds_navigation_destination.dart';
import 'package:design_system/src/common/navigation/ds_navigation_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The main navigation of a wide or short window (a tablet, a phone in
/// landscape): a column of `Shared/NavigationItem`s along the start edge.
///
/// A 96 wide strip on `Surface` with a hairline along its end edge, from the
/// top safe-area padding down,
/// with the [destinations] stacked from the top, 8 apart; it keeps the
/// start-side safe-area padding (a landscape notch) and scrolls when the
/// window is too low for every item. Tapping a destination calls
/// [onSelected] with its index, also for the selected one (a screen can
/// scroll to its top). [selectedIndex] null selects nothing; a disabled
/// destination is not tappable.
///
/// The items grow with large text up to
/// `DsSize.navigationRailMaxTextScale`, like the bottom navigation. ↑ / ↓
/// move focus between the items, Tab visits each one. Screen readers get a
/// navigation group named [semanticLabel] with buttons that report their
/// selected state; a badge's meaning joins its item's label.
class DsNavigationRail extends StatelessWidget {
  const DsNavigationRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
  }) : assert(
         destinations.length >= 1 && destinations.length <= 7,
         'The navigation rail has 1 to 7 destinations',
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

  /// The name of the navigation group for screen readers.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final startInset = switch (Directionality.of(context)) {
      TextDirection.ltr => padding.left,
      TextDirection.rtl => padding.right,
    };
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: DsSize.navigationRailMaxTextScale,
      child: Semantics(
        role: SemanticsRole.navigation,
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.dsColors.surface,
            border: BorderDirectional(
              end: BorderSide(color: context.dsColors.outlineVariant),
            ),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: startInset),
            child: SizedBox(
              width: DsSize.navigationRailWidth,
              child: DsArrowFocusGroup(
                axis: Axis.vertical,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: padding.top + DsSpacing.spacing8,
                    bottom: padding.bottom + DsSpacing.spacing8,
                    left: DsSpacing.spacing8,
                    right: DsSpacing.spacing8,
                  ),
                  child: Column(
                    spacing: DsSpacing.spacing8,
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        DsNavigationItem(
                          label: destinations[i].label,
                          icon: destinations[i].icon,
                          selectedIcon: destinations[i].selectedIcon,
                          selected: i == selectedIndex,
                          badge: destinations[i].badge,
                          onPressed: destinations[i].enabled
                              ? () => onSelected(i)
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
