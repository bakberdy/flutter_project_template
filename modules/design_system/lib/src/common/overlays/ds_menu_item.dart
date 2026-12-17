import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One row of `Shared/Menu`: a `Shared/ListItem` in the Actions and
/// Selection types, a `Shared/ListItem/Settings` in the Sheet type.
@immutable
class DsMenuItem {
  const DsMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.selectedIcon,
    this.description,
    this.selected = false,
    this.enabled = true,
    this.destructive = false,
    this.separated = false,
  }) : assert(label != '', 'A menu item needs a label');

  /// Figma `Label` (`Title` in the Sheet type).
  final String label;

  /// Figma `Outline Icon` (`Leading Icon` in the Sheet type); null shows
  /// none, for example in a list of plain choices.
  final DsIcons? icon;

  /// Figma `Filled Icon`, shown while [selected].
  final DsIcons? selectedIcon;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// The current choice in a Selection menu.
  final bool selected;

  /// Figma `Availability`.
  final bool enabled;

  /// Label and icon in `Error` (Figma `Tone=Destructive`). No confirmation
  /// is added: the caller asks for one when the action is irreversible.
  final bool destructive;

  /// Figma `Show Divider`: a divider separates this row from the rows
  /// above it.
  final bool separated;

  /// Runs when the row is chosen; a menu opened with `DsMenu.show`
  /// closes first.
  final VoidCallback onSelected;
}
