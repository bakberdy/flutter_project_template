import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/common/navigation/internal/ds_vertical_navigation_item.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One destination of a bottom navigation bar.
///
/// A 56 × 32 indicator holds the icon and the badge, with the
/// `label/medium` label below; the whole slot (at least 80 wide) is the hit
/// area. The selected item swaps [icon] for [selectedIcon]. [onPressed] null
/// is disabled. Screen readers get a button with the selected state; the
/// badge's meaning joins the label.
class DsNavigationItem extends StatelessWidget {
  const DsNavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onPressed,
    this.badge,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'A navigation item needs a label');

  /// Text below the indicator.
  final String label;

  /// Outline icon, shown while not selected.
  final DsIcons icon;

  /// Filled icon, shown while selected.
  final DsIcons selectedIcon;

  final bool selected;

  final VoidCallback? onPressed;

  /// A dot or a count on the icon.
  final DsBadge? badge;

  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => DsVerticalNavigationItem(
    label: label,
    icon: selected ? selectedIcon : icon,
    selected: selected,
    onPressed: onPressed,
    badge: badge,
    focusNode: focusNode,
  );
}
