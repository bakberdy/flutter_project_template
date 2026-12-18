import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_field_input.dart';
import 'package:design_system/src/common/inputs/ds_text_field.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_label.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One limit of `Shared/RangeField`: the `Shared/TextField/Filled/Compact`
/// instance without its supporting line (the field shows one message for
/// both limits). Label `title/medium` over a 48 dp control, 8 apart; a
/// whole-number input of at most [maxDigits] digits, with a leading minus
/// only when [signed]. Spaces (group separators) are dropped; any other
/// character rejects the edit, so a paste of "20-30" changes nothing.
class DsRangeLimitInput extends StatelessWidget {
  const DsRangeLimitInput({
    required this.label,
    required this.semanticLabel,
    required this.controller,
    required this.focusNode,
    required this.availability,
    required this.error,
    required this.hint,
    required this.signed,
    required this.textInputAction,
    required this.onSubmitted,
    this.autofocus = false,
    super.key,
  });

  /// Most digits a limit takes: it stays a safe integer on every platform.
  static const int maxDigits = 9;

  /// Figma `Label` of the instance ("От", "До").
  final String label;

  /// Accessible name: the field label and [label].
  final String semanticLabel;
  final TextEditingController controller;
  final FocusNode focusNode;
  final DsFieldAvailability availability;
  final bool error;

  /// The field's helper or error message, read with the input.
  final String? hint;
  final bool signed;
  final TextInputAction textInputAction;
  final ValueChanged<String> onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final style = DsFieldStyle.of(
      context.dsColors,
      context.dsText,
      appearance: DsTextFieldAppearance.filled,
      availability: availability,
      error: error,
      focused: focusNode.hasFocus,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing8,
      children: [
        DsFieldLabel(
          label: label,
          required: false,
          style: style.labelStyle,
          color: style.label,
          requiredColor: style.requiredMark,
        ),
        DsFieldControl(
          appearance: DsTextFieldAppearance.filled,
          availability: availability,
          error: error,
          focusNode: focusNode,
          minHeight: DsSize.textFieldCompact,
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
          ),
          child: DsFieldInput(
            controller: controller,
            focusNode: focusNode,
            availability: availability,
            label: semanticLabel,
            hint: hint,
            invalid: error && !availability.isDisabled,
            inputColor: style.input,
            placeholderColor: style.placeholder,
            keyboardType: TextInputType.numberWithOptions(signed: signed),
            textInputAction: textInputAction,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: autofocus,
            inputFormatters: [_LimitFormatter(signed: signed)],
            onSubmitted: onSubmitted,
          ),
        ),
      ],
    );
  }
}

/// Keeps a limit text a whole number: drops spaces, rejects any other
/// non-digit (a minus only first and only when signed) and more than
/// [DsRangeLimitInput.maxDigits] digits.
class _LimitFormatter extends TextInputFormatter {
  _LimitFormatter({required bool signed})
    : _pattern = RegExp(
        signed
            ? '^-?\\d{0,${DsRangeLimitInput.maxDigits}}\$'
            : '^\\d{0,${DsRangeLimitInput.maxDigits}}\$',
      );

  final RegExp _pattern;
  static final RegExp _spaces = RegExp(r'\s');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(_spaces, '');
    if (!_pattern.hasMatch(text)) return oldValue;
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
