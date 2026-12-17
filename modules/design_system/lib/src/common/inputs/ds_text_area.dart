import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_field_input.dart';
import 'package:design_system/src/common/inputs/ds_text_field.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_label.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_supporting.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TextArea`: multiline text entry in the Filled style. The control
/// is at least 128 high with 16 padding and grows with its content; the
/// counter under it follows the text.
class DsTextArea extends StatefulWidget {
  const DsTextArea({
    required this.label,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.showCounter = true,
    this.maxLength,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    this.onChanged,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    super.key,
  }) : assert(label != '', 'A text area needs a persistent label');

  /// Figma `Label`.
  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Placeholder`.
  final String? placeholder;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Error Message`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Show Counter`; shown only with a [maxLength].
  final bool showCounter;
  final int? maxLength;
  final bool required;

  /// Figma `Availability`.
  final DsFieldAvailability availability;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  @override
  State<DsTextArea> createState() => _DsTextAreaState();
}

class _DsTextAreaState extends State<DsTextArea> with DsFieldOwner<DsTextArea> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = widget.errorText;
    final style = DsFieldStyle.of(
      context.dsColors,
      context.dsText,
      appearance: DsTextFieldAppearance.filled,
      availability: availability,
      error: error != null,
      focused: focusNode.hasFocus,
      multiline: true,
    );
    final message = error ?? widget.helperText;
    final maxLength = widget.maxLength;
    final counter = widget.showCounter && maxLength != null
        ? DesignSystemLocalizations.of(
            context,
          ).fieldCounter(controller.text.characters.length, maxLength)
        : null;

    return DsFieldRoot(
      children: [
        DsFieldLabel(
          label: widget.label,
          required: widget.required,
          style: style.labelStyle,
          color: style.label,
          requiredColor: style.requiredMark,
        ),
        DsFieldControl(
          appearance: DsTextFieldAppearance.filled,
          availability: availability,
          error: error != null,
          focusNode: focusNode,
          multiline: true,
          minHeight: DsSize.textAreaMin,
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: DsFieldInput(
              controller: controller,
              focusNode: focusNode,
              availability: availability,
              label: widget.label,
              hint: message,
              invalid: error != null && !disabled,
              required: widget.required,
              inputColor: style.input,
              placeholderColor: style.placeholder,
              placeholder: widget.placeholder,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: widget.textCapitalization,
              autofocus: widget.autofocus,
              maxLength: maxLength,
              maxLines: null,
              onChanged: widget.onChanged,
            ),
          ),
        ),
        if (message != null || counter != null)
          DsFieldSupporting(
            message: message,
            kind: error != null
                ? DsSupportingKind.error
                : DsSupportingKind.helper,
            disabled: disabled,
            counter: counter,
          ),
      ],
    );
  }
}
