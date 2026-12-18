import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/selection/internal/ds_chip_frame.dart';
import 'package:design_system/src/common/selection/internal/ds_remove_hit_area.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Input`: an entered or chosen value that can be removed,
/// for example an interest in the profile or a recipient.
///
/// Filled `Surface Container High` without a stroke. The trailing remove
/// target (named "Remove {label}") has a 48 × 48 hit area from the glyph
/// outward, never over the label, and calls [onRemoved]; so do Backspace
/// and Delete while the chip or its remove target has focus. A tap on the
/// remove target never fires [onPressed]. While removable, the chip body
/// stays focusable even without [onPressed]. Disabled hides the removal.
class DsInputChip extends StatefulWidget {
  const DsInputChip({
    required this.label,
    required this.onRemoved,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`.
  final String label;

  /// Null is `Show Remove=false`.
  final VoidCallback? onRemoved;

  /// Tap on the chip body, for example to edit the value.
  final VoidCallback? onPressed;

  /// Figma `Availability`.
  final bool enabled;

  @override
  State<DsInputChip> createState() => _DsInputChipState();
}

class _DsInputChipState extends State<DsInputChip> {
  final _removeKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final enabled = widget.enabled;
    final label = widget.label;
    final onRemoved = enabled ? widget.onRemoved : null;
    final VoidCallback? onTap;
    if (!enabled) {
      onTap = null;
    } else {
      // A removable chip without onPressed keeps a no-op tap so the body
      // can take focus and receive Backspace / Delete.
      onTap = widget.onPressed ?? (onRemoved == null ? null : () {});
    }
    final Widget chip = DsChipFrame(
      style: DsActionStyle(
        background: scheme.surfaceContainerHigh,
        content: enabled
            ? scheme.onSurface
            : scheme.onSurface.withValues(alpha: DsState.disabledContent),
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      label: label,
      enabled: enabled,
      onTap: onTap,
      trailing: onRemoved == null
          ? null
          : _RemoveTarget(
              key: _removeKey,
              label: label,
              onRemoved: onRemoved,
            ),
    );
    if (onRemoved == null) return chip;
    return DsRemoveHitArea(
      targetKey: _removeKey,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.backspace): onRemoved,
          const SingleActivator(LogicalKeyboardKey.delete): onRemoved,
        },
        child: chip,
      ),
    );
  }
}

/// Figma `Trailing Icon`: the `Close` glyph in `On Surface Variant`, its
/// own focusable target; `DsRemoveHitArea` gives it 48 × 48.
class _RemoveTarget extends StatelessWidget {
  const _RemoveTarget({
    required this.label,
    required this.onRemoved,
    super.key,
  });

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return DsActionFrame(
      style: DsActionStyle(
        content: scheme.onSurfaceVariant,
        stateLayer: scheme.onSurfaceVariant,
        focusRing: scheme.primary,
      ),
      shape: DsShape.shapeFull,
      enabled: true,
      onTap: onRemoved,
      semanticLabel: context.designL10n.chipRemove(label),
      // DsRemoveHitArea routes taps in the 48 × 48 area; here it only
      // sets the semantics bounds to that same area, which starts at the
      // glyph and never reaches over the label.
      touchTargetAlignment: AlignmentDirectional.centerStart,
      touchTargetWidensHitTest: false,
      child: const DsIcon(DsIcons.close),
    );
  }
}
