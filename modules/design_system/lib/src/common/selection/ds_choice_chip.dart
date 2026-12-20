import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/feedback/ds_haptics.dart';
import 'package:design_system/src/common/selection/internal/ds_chip_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Choice`: one choice of a set that always keeps one
/// selection, for example the sort order.
///
/// Unselected is outlined with a `Primary` label; selected is
/// `Secondary Container` with a check icon, so the state is never shown by
/// color alone. A tap, Space or Enter on an unselected chip calls
/// [onSelected]; a repeated tap on the selected chip keeps the selection
/// and calls nothing.
class DsChoiceChip extends StatelessWidget {
  const DsChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.onReselected,
    this.semanticLabel,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Selection`.
  final bool selected;

  /// The chip asks to become the selection of its set.
  final VoidCallback onSelected;

  /// Figma `Availability`.
  final bool enabled;

  /// A repeated tap on the selected chip, for a choice that opens its own
  /// editor (for example own dates that reopen the range picker); null
  /// keeps the repeated tap a no-op.
  final VoidCallback? onReselected;

  /// What a screen reader says instead of [label], for a short code such
  /// as `S1`; null reads [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final disabledContent = scheme.onSurface.withValues(
      alpha: DsState.disabledContent,
    );
    final DsActionStyle style;
    if (!enabled) {
      style = DsActionStyle(
        background: selected
            ? scheme.onSurface.withValues(alpha: DsState.disabledContainer)
            : null,
        border: selected
            ? null
            : BorderSide(
                color: scheme.outlineVariant,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: DsSize.strokeDefault,
              ),
        content: disabledContent,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      );
    } else {
      final content = selected ? scheme.onSecondaryContainer : scheme.primary;
      style = DsActionStyle(
        background: selected ? scheme.secondaryContainer : null,
        border: BorderSide(
          color: scheme.outline,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: DsSize.strokeDefault,
        ),
        content: content,
        stateLayer: content,
        focusRing: scheme.primary,
      );
    }
    return DsChipFrame(
      style: style,
      label: label,
      semanticLabel: semanticLabel,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      // The selected chip keeps a no-op handler so it stays focusable,
      // hoverable and announced as enabled: it is still part of the set,
      // only a repeated tap must not change anything.
      onTap: enabled
          ? (selected
                ? (onReselected ?? () {})
                : () {
                    DsHaptics.selection();
                    onSelected();
                  })
          : null,
      leading: selected ? const DsIcon(DsIcons.check) : null,
    );
  }
}
