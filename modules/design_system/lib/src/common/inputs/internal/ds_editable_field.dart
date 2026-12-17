import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_field_input.dart';
import 'package:design_system/src/common/inputs/ds_text_field.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_label.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_supporting.dart';
import 'package:design_system/src/common/inputs/internal/ds_filter_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The `Input Mode=Editable` look of the selection fields: a
/// `Shared/TextField/Filled/Compact` (control 48, padding 0 · 16, gap 8)
/// with an optional leading icon, the success `Check` and a trailing
/// chevron button (`Expand More`, `Expand Less` while [expanded]) that
/// calls [onTrailingPressed]. With [trailingIcon] the button shows that
/// icon instead of the chevron (the calendar or clock of a masked
/// field). Built from the story 6 field parts, so
/// label, error, success, read-only and disabled behave as in
/// `DsTextField`.
///
/// [controlKey] marks the control, the anchor of the overlays the field
/// opens. [expanded] (non-null while a list belongs to the field) is
/// announced on the input.
class DsEditableField extends StatelessWidget {
  const DsEditableField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.trailingLabel,
    this.onTrailingPressed,
    this.controlKey,
    this.availability = DsFieldAvailability.enabled,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Accessible name of the chevron button.
  final String trailingLabel;
  final VoidCallback? onTrailingPressed;
  final Key? controlKey;
  final DsFieldAvailability availability;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final DsIcons? leadingIcon;

  /// Replaces the chevron of the trailing button.
  final DsIcons? trailingIcon;
  final bool? expanded;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    final success = error == null ? successText : null;
    final disabled = availability.isDisabled;
    // In a filter row every label looks the same, above a pill or a field.
    final filter = DsFilterScope.of(context);
    final style = DsFieldStyle.of(
      context.dsColors,
      context.dsText,
      appearance: DsTextFieldAppearance.filled,
      availability: availability,
      error: error != null,
      focused: focusNode.hasFocus,
    );
    final message = error ?? success ?? helperText;
    final kind = error != null
        ? DsSupportingKind.error
        : (success != null
              ? DsSupportingKind.success
              : DsSupportingKind.helper);
    final leadingIcon = this.leadingIcon;
    final trailingIcon = this.trailingIcon;
    final showButton = availability.isEnabled;

    return DsFieldRoot(
      children: [
        DsFieldLabel(
          label: label,
          required: required,
          style: filter ? context.dsText.labelLarge : style.labelStyle,
          color: filter && !disabled && error == null
              ? context.dsColors.onSurfaceVariant
              : style.label,
          requiredColor: style.requiredMark,
        ),
        KeyedSubtree(
          key: controlKey,
          child: DsFieldControl(
            appearance: DsTextFieldAppearance.filled,
            availability: availability,
            error: error != null,
            focusNode: focusNode,
            minHeight: DsTextFieldSize.medium.minHeight,
            disabledOutline: false,
            padding: EdgeInsetsDirectional.only(
              start: DsSpacing.spacing16,
              // The 48 dp button keeps the control 48 high.
              end: showButton ? DsSpacing.spacing0 : DsSpacing.spacing16,
            ).resolve(Directionality.of(context)),
            child: Row(
              spacing: dsFieldControlGap,
              children: [
                if (leadingIcon != null) DsIcon(leadingIcon),
                Expanded(
                  child: DsFieldInput(
                    controller: controller,
                    focusNode: focusNode,
                    availability: availability,
                    label: label,
                    hint: message,
                    invalid: error != null && !disabled,
                    required: required,
                    expanded: expanded,
                    inputColor: style.input,
                    placeholderColor: style.placeholder,
                    placeholder: placeholder,
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    textInputAction: textInputAction,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofocus: autofocus,
                  ),
                ),
                if (success != null) const DsIcon(DsIcons.check),
                if (showButton)
                  DsIconButton(
                    icon:
                        trailingIcon ??
                        (expanded ?? false
                            ? DsIcons.expandLess
                            : DsIcons.expandMore),
                    type: DsButtonType.text,
                    semanticLabel: trailingLabel,
                    onPressed: onTrailingPressed,
                  )
                else if (!availability.isReadOnly)
                  DsIcon(trailingIcon ?? DsIcons.expandMore),
              ],
            ),
          ),
        ),
        if (message != null)
          DsFieldSupporting(
            message: message,
            kind: kind,
            disabled: disabled,
          ),
      ],
    );
  }
}
