import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_label.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_root.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_style.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_supporting.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/FormField`: a label with the required asterisk above any
/// [control] (Figma `Control` instance swap) and the supporting message
/// below, 8 apart.
///
/// [errorText] replaces [supportingText] in `Error`; [successText] replaces
/// it in neutral roles. The control and its message are one semantics node
/// named by [label], marked invalid on error. The error, success and
/// availability of a custom [control] are not passed to it: give the control
/// its own state.
class DsFormField extends StatelessWidget {
  const DsFormField({
    required this.label,
    required this.control,
    this.supportingText,
    this.errorText,
    this.successText,
    this.showSupporting = true,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    super.key,
  }) : assert(label != '', 'A form field needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Control`.
  final Widget control;

  /// Figma `Supporting Text`.
  final String? supportingText;

  /// Figma `Supporting / Error`; non-null is `Validation=Error`.
  final String? errorText;

  /// Figma `Supporting / Success`; non-null is `Validation=Success`.
  final String? successText;

  /// Figma `Show Supporting`; an error is always shown.
  final bool showSupporting;

  /// Figma `Required`.
  final bool required;

  /// Figma `Availability`.
  final DsFieldAvailability availability;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final disabled = availability.isDisabled;
    final error = errorText;
    final message =
        error ?? (showSupporting ? successText ?? supportingText : null);
    final labelColor = scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      label: label,
      hint: message,
      isRequired: required,
      enabled: !disabled,
      readOnly: availability.isReadOnly,
      validationResult: error != null && !disabled
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: DsFieldRoot(
        children: [
          // The container node above already carries the label, the hint
          // and the validation result, so the visible texts stay out of
          // semantics instead of being announced twice.
          ExcludeSemantics(
            child: DsFieldLabel(
              label: label,
              required: required,
              style: context.dsText.labelMedium,
              color: disabled
                  ? labelColor.withValues(alpha: DsState.disabledContent)
                  : labelColor,
              requiredColor: scheme.error,
            ),
          ),
          control,
          if (message != null)
            ExcludeSemantics(
              child: DsFieldSupporting(
                message: message,
                kind: error != null
                    ? DsSupportingKind.error
                    : (successText != null
                          ? DsSupportingKind.success
                          : DsSupportingKind.helper),
                disabled: disabled,
              ),
            ),
        ],
      ),
    );
  }
}
