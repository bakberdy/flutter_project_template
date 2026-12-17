import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/foundation.dart';

/// One item of `Shared/SegmentedControl` (`Shared/SegmentedControl/Item`).
@immutable
class DsSegment {
  const DsSegment({required this.label, this.icon, this.enabled = true})
    : assert(label != '', 'A segment needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Icon`; null is `Show Icon=false`.
  final DsIcons? icon;

  /// Figma `Availability` of the item.
  final bool enabled;
}
