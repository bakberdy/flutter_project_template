import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One tab of `Shared/Tabs` (`Shared/Tabs/Item` or `Tabs/Filled/Item`).
@immutable
class DsTab {
  const DsTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  }) : assert(label != '', 'A tab needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Icon`; null is `Show Icon=false`.
  final DsIcons? icon;

  /// Figma `Show Badge`: a dot (Figma) or a count after the label. Its
  /// `semanticLabel` is added to the tab's accessible label.
  final DsBadge? badge;

  /// Figma `Availability` of the tab.
  final bool enabled;
}
