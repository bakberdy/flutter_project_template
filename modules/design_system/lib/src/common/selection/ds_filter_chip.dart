import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/common/selection/internal/ds_chip_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Filter`: toggles one filter, for example a category on the
/// feed. No icon.
///
/// Selected is `On Surface` with a `Surface Container Lowest` label;
/// unselected is outlined (`Outline`, `Outline Variant` while disabled)
/// with an `On Surface Variant` label. A tap, Space or Enter calls
/// [onSelected] with the opposite of [selected].
///
/// Exception to "never by color alone": Figma `Shared/Chip/Filter` has no
/// icon, so the selection is shown by the fill swap only. The selected and
/// unselected fills (and labels) keep at least 3:1 contrast against each
/// other, and screen readers get the selected state.
class DsFilterChip extends StatelessWidget {
  const DsFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Selection`.
  final bool selected;

  final ValueChanged<bool> onSelected;

  /// Figma `Availability`.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final disabledContent = scheme.onSurface.withValues(
      alpha: DsState.disabledContent,
    );
    final DsActionStyle style;
    if (selected) {
      style = DsActionStyle(
        background: enabled
            ? scheme.onSurface
            : scheme.onSurface.withValues(alpha: DsState.disabledContainer),
        content: enabled ? scheme.surfaceContainerLowest : disabledContent,
        stateLayer: scheme.surfaceContainerLowest,
        focusRing: scheme.primary,
      );
    } else {
      style = DsActionStyle(
        border: BorderSide(
          color: enabled ? scheme.outline : scheme.outlineVariant,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: DsSize.strokeDefault,
        ),
        content: enabled ? scheme.onSurfaceVariant : disabledContent,
        stateLayer: scheme.onSurfaceVariant,
        focusRing: scheme.primary,
      );
    }
    return DsChipFrame(
      style: style,
      label: label,
      enabled: enabled,
      selected: selected,
      onTap: enabled
          ? () {
              DsHaptics.selection();
              onSelected(!selected);
            }
          : null,
    );
  }
}
