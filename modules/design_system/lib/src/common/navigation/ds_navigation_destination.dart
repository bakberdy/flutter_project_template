import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One destination of a navigation shell (`Desktop/NavigationRail`,
/// `Product/Mobile/BottomNavigation`, `Product/Desktop/Sidebar`): the data
/// of one `Shared/NavigationItem`.
///
/// A shell shows only the destinations it is given, so a caller hides a
/// section by leaving it out.
@immutable
class DsNavigationDestination {
  const DsNavigationDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge,
    this.enabled = true,
  }) : assert(label != '', 'A navigation destination needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Outline Icon`, shown while not selected.
  final DsIcons icon;

  /// Figma `Filled Icon`, shown while selected.
  final DsIcons selectedIcon;

  /// Figma `Show Badge`: a dot or a count; its `semanticLabel` joins the
  /// item's accessible label.
  final DsBadge? badge;

  /// Figma `Availability`.
  final bool enabled;
}
