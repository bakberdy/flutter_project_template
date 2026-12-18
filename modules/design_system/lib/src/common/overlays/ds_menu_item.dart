import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One row of a menu.
@immutable
class DsMenuItem {
  const DsMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.description,
    this.selected = false,
    this.enabled = true,
    this.destructive = false,
    this.separated = false,
  }) : assert(label != '', 'A menu item needs a label');

  /// Text of the row.
  final String label;

  /// Leading icon; null shows none, for example in a list of plain choices.
  final DsIcons? icon;

  /// Second line under the label; null shows none.
  final String? description;

  /// The current choice of a selection menu.
  final bool selected;

  /// Whether the row reacts.
  final bool enabled;

  /// Label and icon in `Error` . No confirmation
  /// is added: the caller asks for one when the action is irreversible.
  final bool destructive;

  /// A divider separates this row from the rows
  /// above it.
  final bool separated;

  /// Runs when the row is chosen; a menu opened with `DsMenu.show`
  /// closes first.
  final VoidCallback onSelected;
}
