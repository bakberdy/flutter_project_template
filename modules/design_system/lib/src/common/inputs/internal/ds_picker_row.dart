import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_filter_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/theme/ds_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The picker row of the `…/Picker` fields (Figma rule "Строка-выбор и
/// счётчик", 11.11.2026): the label column at the start (`title/medium`,
/// required asterisk, helper or error `body/small` 4 below) and the value
/// "pill" at the end, 16 apart.
///
/// Pill: `Surface Container High`, Corner/Full, at least 40 high, padding
/// 8 · 8 · 8 · 16 (12 at the start with a 20 dp leading icon), gap 4; the
/// value or placeholder in `label/large`, one line, at most 180 wide; the
/// trailing `Expand More`, `Expand Less` while [open]. Hovered and pressed:
/// `Surface Container Highest`. Keyboard focus and [open]: a 2 dp `Primary`
/// stroke inside; an error: an `Error` stroke inside (1 dp, 2 dp while
/// focused). Read-only: `Surface Container Low`, no chevron, does not
/// open. Disabled: the row at 38 %, not focusable.
///
/// The whole row (at least 48 high) is the target: a tap, Enter or Space
/// calls [onOpen] with the pill's context, the anchor of the overlay.
/// Below the width where the pill would get less than 80, the pill goes
/// under the label. Under [DsDesktopTheme] the label is always above and
/// the pill fills the field, 48 high, with the helper or error below it, as
/// in a text field; in a `DsFilterRow` the label is `label/large` `On
/// Surface Variant`. [onClear] adds a clear button after the pill.
/// Semantics: one button named by the label, valued by the value (or the
/// placeholder), hinted by the helper or error, `expanded` while [open].
class DsPickerRow extends StatefulWidget {
  const DsPickerRow({
    required this.label,
    required this.onOpen,
    this.valueText,
    this.placeholder,
    this.leadingIcon,
    this.helperText,
    this.errorText,
    this.required = false,
    this.open = false,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.onClear,
    super.key,
  });

  final String label;

  /// Called with the pill's context; null for a row that cannot open.
  final ValueChanged<BuildContext>? onOpen;

  /// The shown value; null shows [placeholder].
  final String? valueText;
  final String? placeholder;
  final DsIcons? leadingIcon;
  final String? helperText;
  final String? errorText;
  final bool required;
  final bool open;
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Non-null shows a clear button (`Close`, named "Clear") after the pill
  /// while a value is shown and the row is enabled.
  final VoidCallback? onClear;

  @override
  State<DsPickerRow> createState() => _DsPickerRowState();
}

class _DsPickerRowState extends State<DsPickerRow> {
  final GlobalKey _pillKey = GlobalKey();
  bool _hovered = false;
  bool _pressed = false;
  bool _focusHighlight = false;

  bool get _interactive =>
      widget.availability.isEnabled && widget.onOpen != null;

  void _open() {
    final pill = _pillKey.currentContext;
    if (!_interactive || pill == null) return;
    widget.onOpen?.call(pill);
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final readOnly = availability.isReadOnly;
    final error = disabled ? null : widget.errorText;
    final supporting = error ?? widget.helperText;
    final value = widget.valueText;
    final shown = value ?? widget.placeholder;
    final interactive = _interactive;
    final leadingIcon = widget.leadingIcon;
    final filter = DsFilterScope.of(context);
    final above = filter || DsDesktopTheme.of(context);
    final labelStyle = filter
        ? text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)
        : text.titleMedium?.copyWith(color: scheme.onSurface);

    final Color fill;
    if (readOnly) {
      fill = scheme.surfaceContainerLow;
    } else if (interactive && (_hovered || _pressed)) {
      fill = scheme.surfaceContainerHighest;
    } else {
      fill = scheme.surfaceContainerHigh;
    }
    final emphasized = !disabled && (_focusHighlight || widget.open);
    final BorderSide stroke;
    if (error != null) {
      stroke = BorderSide(
        color: scheme.error,
        width: emphasized ? DsSize.strokeEmphasized : DsSize.strokeDefault,
      );
    } else if (emphasized) {
      stroke = context.dsElevations.focusIndicator.copyWith(
        color: scheme.primary,
      );
    } else {
      stroke = BorderSide.none;
    }

    final pill = DecoratedBox(
      key: _pillKey,
      decoration: ShapeDecoration(
        color: fill,
        shape: StadiumBorder(side: stroke),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: above ? DsSize.buttonMedium : DsSize.pickerRowPill,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            leadingIcon == null ? DsSpacing.spacing16 : DsSpacing.spacing12,
            DsSpacing.spacing8,
            DsSpacing.spacing8,
            DsSpacing.spacing8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing4,
            children: [
              if (leadingIcon != null)
                DsIcon(
                  leadingIcon,
                  size: DsSize.pickerRowIcon,
                  color: scheme.onSurfaceVariant,
                ),
              if (above && shown == null) const Spacer(),
              if (shown != null)
                Flexible(
                  // Under its label the value takes the pill's width, so the
                  // chevron sits at its end.
                  fit: above ? FlexFit.tight : FlexFit.loose,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: above
                          ? double.infinity
                          : DsSize.pickerRowValueMaxWidth,
                    ),
                    child: Text(
                      shown,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: text.labelLarge?.copyWith(
                        color: value == null
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              if (!readOnly && (widget.onOpen != null || disabled))
                DsIcon(
                  widget.open ? DsIcons.expandLess : DsIcons.expandMore,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );

    final labelRow = ExcludeSemantics(
      child: Row(
        spacing: DsSpacing.spacing4,
        children: [
          Flexible(child: Text(widget.label, style: labelStyle)),
          if (widget.required)
            Text('*', style: labelStyle?.copyWith(color: scheme.error)),
        ],
      ),
    );
    // An error is announced when it appears; the row also reads it as hint.
    final supportingText = error != null
        ? Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              error,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          )
        : supporting != null
        ? ExcludeSemantics(
            child: Text(
              supporting,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          )
        : null;
    final labelColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing4,
      children: [labelRow, ?supportingText],
    );

    final onClear = widget.onClear;
    final clear = onClear != null && value != null && availability.isEnabled
        ? DsIconButton(
            icon: DsIcons.close,
            type: DsButtonType.text,
            semanticLabel: DesignSystemLocalizations.of(context).fieldClear,
            onPressed: onClear,
          )
        : null;
    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: ExcludeSemantics(child: pill)),
        ?clear,
      ],
    );

    final fieldBelowLabel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        // A filter keeps its helper over the pill, so the pills of the row
        // stay on one line; a form field has it below, like a text field.
        if (filter) labelColumn else labelRow,
        Row(
          children: [
            Expanded(child: ExcludeSemantics(child: pill)),
            ?clear,
          ],
        ),
        if (!filter) ?supportingText,
      ],
    );

    final row = LayoutBuilder(
      builder: (context, constraints) {
        // The label column keeps at least 120 and the pill gets the rest;
        // when that leaves the pill less than its own minimum, the pill
        // goes under the label.
        final reserved = clear == null ? 0 : DsSize.touchTargetMobile;
        final pillMax = constraints.hasBoundedWidth
            ? constraints.maxWidth -
                  DsSpacing.spacing16 -
                  DsSize.pickerRowLabelMinWidth -
                  reserved
            : double.infinity;
        if (pillMax < DsSize.pickerRowPillMinWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing8,
            children: [labelColumn, trailing],
          );
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DsSize.touchTargetMobile,
          ),
          child: Row(
            spacing: DsSpacing.spacing16,
            children: [
              Expanded(child: labelColumn),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: pillMax + reserved),
                child: trailing,
              ),
            ],
          ),
        );
      },
    );

    final control = FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: !disabled,
      mouseCursor: interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (value) {
        if (_focusHighlight != value) setState(() => _focusHighlight = value);
      },
      onShowHoverHighlight: _setHovered,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _open();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: interactive ? _open : null,
        onTapDown: interactive ? (_) => _setPressed(true) : null,
        onTapUp: interactive ? (_) => _setPressed(false) : null,
        onTapCancel: interactive ? () => _setPressed(false) : null,
        child: above ? fieldBelowLabel : row,
      ),
    );

    return DsFieldRoot(
      children: [
        Opacity(
          opacity: disabled ? DsState.disabledContent : 1,
          child: Semantics(
            container: true,
            button: true,
            enabled: !disabled,
            readOnly: readOnly,
            expanded: readOnly || widget.onOpen == null ? null : widget.open,
            isRequired: widget.required,
            validationResult: error != null
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            label: widget.label,
            value: shown,
            hint: supporting,
            onTap: interactive ? _open : null,
            child: control,
          ),
        ),
      ],
    );
  }
}
