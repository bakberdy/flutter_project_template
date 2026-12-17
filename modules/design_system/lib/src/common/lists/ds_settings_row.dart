import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/common/display/ds_badge.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/lists/ds_grouped_row.dart';
import 'package:design_system/src/common/lists/internal/ds_list_group_scope.dart';
import 'package:design_system/src/common/lists/internal/ds_list_row_frame.dart';
import 'package:design_system/src/common/lists/internal/ds_settings_leading_tile.dart';
import 'package:design_system/src/common/lists/internal/ds_settings_row_content.dart';
import 'package:design_system/src/common/selection/ds_switch.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The colour role of a leading icon drawn on a tonal tile (the profile
/// menu): the container role of the tile and its on-colour for the icon.
enum DsSettingsLeadingTone { primary, secondary, tertiary }

/// Figma property `Accessory` of `Shared/ListItem/Settings`.
enum DsSettingsAccessory {
  /// A navigation row; `Arrow Forward` in `Outline`, mirrored in RTL.
  chevron,

  /// Figma `Switch`: a `DsSwitch` that toggles alone.
  toggle,

  /// One choice of several; the `Check` glyph marks the selected row.
  check,

  /// No accessory: a value row or an action.
  none,
}

/// `Shared/ListItem/Settings`: the mobile grouped-list row, placed in a
/// `DsListGroup` (the group clips the corners; the row has none).
///
/// At least 56 high, padding 8 · 16, gap 12; it grows for a description
/// and for the switch. The title wraps; [value] keeps at most half the
/// row and ellipsizes. [tone] destructive draws the leading icon and the
/// title in `Error`.
///
/// Behaviour by [accessory]:
/// * chevron / none: the whole row is the target of [onTap]; without
///   [onTap] the row is static and shows no chevron.
/// * toggle: the switch shows [selected] and calls [onSwitchChanged]; a
///   tap on the switch never also fires [onTap]. Without [onTap] the whole
///   row toggles the switch and is announced as the switch. Without
///   [onSwitchChanged] the switch is drawn disabled.
/// * check: the row shows the `Check` glyph while [selected] and is
///   announced as selected in a mutually exclusive group; a tap calls
///   [onTap].
///
/// [loading] ignores taps and shows the 20 dp spinner in the accessory
/// slot (a toggle row keeps the size of the switch it replaces); [enabled]
/// false draws the row at the disabled opacity and ignores input.
class DsSettingsRow extends StatelessWidget implements DsGroupedRow {
  const DsSettingsRow({
    required this.title,
    this.description,
    this.leadingIcon,
    this.leadingTone,
    this.value,
    this.valueMaxLines = 1,
    this.badge,
    this.accessory = DsSettingsAccessory.chevron,
    this.tone = DsActionTone.normal,
    this.selected = false,
    this.onSwitchChanged,
    this.onTap,
    this.enabled = true,
    this.loading = false,
    super.key,
  }) : assert(title != '', 'A settings row needs a title'),
       assert(
         valueMaxLines == null || valueMaxLines > 0,
         'valueMaxLines must be positive',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Figma `Leading Icon`; null is `Show Leading=false`.
  final DsIcons? leadingIcon;

  /// Draws [leadingIcon] on a rounded tonal tile of this colour role
  /// instead of bare; null keeps the bare icon. Ignored for a destructive
  /// row, whose icon stays `Error`.
  final DsSettingsLeadingTone? leadingTone;

  /// Figma `Value`; null is `Show Value=false`.
  final String? value;

  /// Lines the value may take before an ellipsis; Figma's one line by
  /// default, null to wrap without limit (for an id or an e-mail that must
  /// stay readable). The value keeps at most half of the width it shares
  /// with the title either way.
  final int? valueMaxLines;

  /// Figma `Badge`; null is `Show Badge=false`.
  final DsBadge? badge;

  final DsSettingsAccessory accessory;

  /// Figma `Tone`: Default or Destructive.
  final DsActionTone tone;

  /// Check: the selected row. Toggle: the switch is On.
  final bool selected;

  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;

  /// Figma `Availability`.
  final bool enabled;

  final bool loading;

  @override
  bool get hasLeading => leadingIcon != null;

  DsSettingsLeadingTile? _tile(ColorScheme scheme) => switch (leadingTone) {
    DsSettingsLeadingTone.primary => DsSettingsLeadingTile(
      fill: scheme.primaryContainer,
      icon: scheme.onPrimaryContainer,
    ),
    DsSettingsLeadingTone.secondary => DsSettingsLeadingTile(
      fill: scheme.secondaryContainer,
      icon: scheme.onSecondaryContainer,
    ),
    DsSettingsLeadingTone.tertiary => DsSettingsLeadingTile(
      fill: scheme.tertiaryContainer,
      icon: scheme.onTertiaryContainer,
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final destructive = tone == DsActionTone.destructive;
    final onSwitchChanged = this.onSwitchChanged;
    final toggle = accessory == DsSettingsAccessory.toggle;
    // A switch row without its own action toggles from anywhere.
    final rowToggles = toggle && onTap == null && onSwitchChanged != null;

    final Widget? accessoryWidget;
    if (loading) {
      final spinner = DsActionSpinner(color: scheme.primary);
      // The spinner takes the place of the switch and keeps its size, so
      // the row and its wrapped description do not change while it saves.
      accessoryWidget = toggle
          ? SizedBox(
              width: DsSize.switchTarget,
              height: DsSize.touchTargetMobile,
              child: Center(child: spinner),
            )
          : spinner;
    } else {
      accessoryWidget = switch (accessory) {
        // A chevron promises navigation; a row without an action has none.
        DsSettingsAccessory.chevron => onTap == null ? null : const _Chevron(),
        DsSettingsAccessory.check =>
          selected
              ? DsIcon(DsIcons.check, color: scheme.primary)
              : const SizedBox.square(dimension: DsSize.icon),
        DsSettingsAccessory.toggle => _Switch(
          selected: selected,
          enabled: enabled,
          label: title,
          onChanged: onSwitchChanged,
          partOfRow: rowToggles || !enabled,
        ),
        DsSettingsAccessory.none => null,
      };
    }

    final VoidCallback? onRowTap;
    if (rowToggles) {
      onRowTap = () => onSwitchChanged(!selected);
    } else {
      onRowTap = onTap;
    }

    return DsListRowFrame(
      // No corners of its own; the first and last rows of a group take the
      // group corners, so the focus ring is not cut by the group clip.
      shape: RoundedRectangleBorder(
        borderRadius: DsListGroupScope.radiusOf(context),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing8,
      ),
      minHeight: DsSize.listItem56,
      stateLayer: destructive ? scheme.error : scheme.onSurface,
      focusRing: scheme.primary,
      onTap: onRowTap,
      enabled: enabled,
      busy: loading,
      selected: accessory == DsSettingsAccessory.check ? selected : null,
      inMutuallyExclusiveGroup: accessory == DsSettingsAccessory.check,
      toggled: rowToggles || (toggle && !enabled) ? selected : null,
      child: DsSettingsRowContent(
        title: title,
        titleColor: destructive ? scheme.error : scheme.onSurface,
        leadingIcon: leadingIcon,
        leadingColor: destructive ? scheme.error : scheme.primary,
        leadingTile: destructive ? null : _tile(scheme),
        description: description,
        value: value,
        valueMaxLines: valueMaxLines,
        badge: badge,
        accessory: accessoryWidget,
      ),
    );
  }
}

/// Figma `Chevron`: `Arrow Forward` 20 in `Outline`, pointing to the end.
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: DsIcon(
      DsIcons.arrowForward,
      size: DsSize.settingsChevron,
      color: context.dsColors.outline,
    ),
  );
}

/// The `Shared/Switch` accessory. When the row itself toggles (or is
/// disabled), the switch is drawn but the row is the one focus stop and
/// semantics node; a disabled row also ignores taps on the switch. The
/// row draws the disabled opacity, so the switch keeps its enabled paint.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.selected,
    required this.enabled,
    required this.label,
    required this.onChanged,
    required this.partOfRow,
  });

  final bool selected;
  final bool enabled;
  final String label;
  final ValueChanged<bool>? onChanged;
  final bool partOfRow;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final Widget control = DsSwitch(
      selected: selected,
      onChanged: onChanged ?? (_) {},
      availability: onChanged == null
          ? DsFieldAvailability.disabled
          : DsFieldAvailability.enabled,
      semanticLabel: label,
    );
    if (!partOfRow) return control;
    return IgnorePointer(
      ignoring: !enabled,
      child: ExcludeFocus(child: ExcludeSemantics(child: control)),
    );
  }
}
