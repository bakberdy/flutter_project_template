import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ToggleIconButton`: an icon-only on/off control, fixed 48 × 48,
/// for example the bookmark of an event card.
///
/// The state is never shown by color alone: [unselectedIcon] and
/// [selectedIcon] are an Outline / Filled pair. A tap calls [onChanged]
/// with the opposite of [selected]; null [onChanged] is
/// `Availability=Disabled`.
class DsToggleIconButton extends StatelessWidget {
  const DsToggleIconButton({
    required this.selected,
    required this.unselectedIcon,
    required this.selectedIcon,
    required this.semanticLabel,
    required this.onChanged,
    super.key,
  }) : assert(semanticLabel != '', 'A toggle button needs an accessible name');

  /// Figma `Selection`.
  final bool selected;

  /// Figma `Unselected Icon`.
  final DsIcons unselectedIcon;

  /// Figma `Selected Icon`.
  final DsIcons selectedIcon;

  /// Localized accessible name, for example «Добавить в закладки».
  final String semanticLabel;

  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    final accent = selected ? scheme.primary : scheme.onSurfaceVariant;
    final Color content;
    if (enabled) {
      content = accent;
    } else {
      content = (selected ? scheme.onSurface : scheme.onSurfaceVariant)
          .withValues(alpha: DsState.disabledContent);
    }

    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DsActionFrame(
        style: DsActionStyle(
          content: content,
          stateLayer: accent,
          focusRing: scheme.primary,
        ),
        shape: DsShape.shapeFull,
        enabled: enabled,
        toggled: selected,
        onTap: enabled ? () => onChanged(!selected) : null,
        semanticLabel: semanticLabel,
        minSize: const Size.square(DsSize.touchTargetMobile),
        padding: const EdgeInsets.all(DsSpacing.spacing12),
        child: DsIcon(selected ? selectedIcon : unselectedIcon),
      ),
    );
  }
}
