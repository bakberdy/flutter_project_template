import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/selection/internal/ds_selection_control.dart';
import 'package:design_system/src/common/selection/internal/ds_switch_track.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Switch`: an on/off preference that applies immediately, never a
/// submit action.
///
/// A tap, Space, Enter, or a drag of the thumb past half its travel
/// toward the other side (mirrored in RTL) calls [onChanged] with the
/// opposite of [selected]. With a [label] the row
/// fills its parent and is the tap target; without one the control is
/// 64 × 48 and [semanticLabel] names it.
class DsSwitch extends StatefulWidget {
  const DsSwitch({
    required this.selected,
    required this.onChanged,
    this.availability = DsFieldAvailability.enabled,
    this.label,
    this.description,
    this.semanticLabel,
    super.key,
  }) : assert(
         (label ?? semanticLabel ?? '') != '',
         'A switch needs a label or a semanticLabel',
       ),
       assert(
         description == null || label != null,
         'A description needs a label',
       );

  /// Figma `Selection`: On when true.
  final bool selected;

  final ValueChanged<bool> onChanged;

  /// Figma `Availability`.
  final DsFieldAvailability availability;

  /// Figma `Label`; null hides the `Label Block`.
  final String? label;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Accessible name when there is no [label].
  final String? semanticLabel;

  @override
  State<DsSwitch> createState() => _DsSwitchState();
}

class _DsSwitchState extends State<DsSwitch> {
  /// Half the distance between the Off and On thumb centres, which sit
  /// half a track height in from each end.
  static const double _halfTravel =
      (DsSize.switchTrackWidth - DsSize.switchTrackHeight) / 2;

  double _dragOffset = 0;

  void _toggle() {
    DsHaptics.selection();
    widget.onChanged(!widget.selected);
  }

  @override
  Widget build(BuildContext context) => DsSelectionControl(
    availability: widget.availability,
    onActivate: () => widget.onChanged(!widget.selected),
    onDragUpdate: (distance) => setState(() => _dragOffset = distance),
    onDragEnd: (distance) {
      // Toggle only past half the thumb travel, away from the current side.
      if (!widget.selected && distance >= _halfTravel) _toggle();
      if (widget.selected && distance <= -_halfTravel) _toggle();
    },
    indicator: DsSwitchTrack(
      selected: widget.selected,
      dragOffset: _dragOffset,
    ),
    ringShape: DsShape.shapeFull,
    // Figma draws an `On Primary` ring around the On track, which is
    // invisible on the surface; `Primary` keeps it visible.
    ringColor: context.dsColors.primary,
    targetSize: const Size(
      DsSize.switchTarget,
      DsSize.touchTargetMobile,
    ),
    label: widget.label,
    description: widget.description,
    semanticLabel: widget.semanticLabel,
    toggled: widget.selected,
  );
}
