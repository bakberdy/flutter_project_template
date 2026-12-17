import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// One screen of a section in [SectionNavigation].
@immutable
class SectionLink {
  const SectionLink({
    required this.label,
    required this.onPressed,
    this.badge,
  }) : assert(label != '', 'A section link needs a label');

  final String label;

  /// Opens the screen; not called for the screen already shown.
  final VoidCallback onPressed;

  /// A count or a dot after the label; its `semanticLabel` joins the
  /// link's accessible name.
  final DsBadge? badge;
}

/// `Product/Desktop/SectionNavigation`: the screens of one admin section
/// (Queue / Age reviews / Alerts / Stop words), in the `navigation` slot of
/// `AdminPageHeader`.
///
/// Links as wide as their labels (`Shared/Tabs/Item`) from the left edge of
/// the page, over an `Outline Variant` line that runs across it. They open
/// screens, so a screen reader gets a navigation landmark named
/// [semanticLabel] with links, the shown one marked as current; ← / → move
/// focus between them. The row scrolls sideways when it does not fit.
///
/// Parts of one screen (the tabs of a profile) are not a section: use
/// `DsTabs(layout: DsTabsLayout.scrollable)`, which looks the same.
class SectionNavigation extends StatelessWidget {
  const SectionNavigation({
    required this.links,
    required this.selectedIndex,
    required this.semanticLabel,
    super.key,
  }) : assert(
         selectedIndex >= 0 && selectedIndex < links.length,
         'selectedIndex must point to a link',
       );

  /// The screens the staff role can open, in order.
  final List<SectionLink> links;

  /// The screen shown.
  final int selectedIndex;

  /// Accessible name of the navigation, for example "Moderation screens".
  final String semanticLabel;

  /// Whether there is a choice to show: a role with one screen sees no
  /// navigation.
  bool get isVisible => links.length > 1;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.dsColors.outlineVariant),
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DsArrowFocusGroup(
              axis: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, link) in links.indexed)
                    DsNavigationTab(
                      label: link.label,
                      badge: link.badge,
                      selected: i == selectedIndex,
                      onPressed: i == selectedIndex ? _stay : link.onPressed,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _stay() {}
}
