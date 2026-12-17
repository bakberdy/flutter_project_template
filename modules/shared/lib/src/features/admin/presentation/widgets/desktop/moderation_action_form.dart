import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The text field of one line of `ModerationActionForm` (the duration,
/// the evidence reference): its texts and its controller.
@immutable
class ActionTextInput {
  const ActionTextInput({
    required this.label,
    required this.controller,
    this.helperText,
    this.errorText,
    this.maxLength,
    this.digitsOnly = false,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final String? helperText;
  final String? errorText;
  final int? maxLength;

  /// Only digits can be typed (a number of days).
  final bool digitsOnly;

  /// The field has to be filled: its label carries the asterisk.
  final bool required;
}

/// The "also suspend" step of the form (the P19 flow, BRQ-13 AC5): a
/// checkbox that, when ticked, shows the duration of the second action.
@immutable
class ActionFollowUp {
  const ActionFollowUp({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.duration,
  });

  /// "Also suspend the owner".
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Shown while [value] is true.
  final ActionTextInput duration;
}

/// A yes-or-no option of the form, shown as a checkbox after the duration
/// (for example "Suspected minor" on a suspension, BRQ-13 A7).
@immutable
class ActionFlag {
  const ActionFlag({
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// What ticking the option does, under the checkbox.
  final String? helperText;
}

/// `Product/Desktop/Moderation/ActionForm`: the fields of the dialog in
/// which a moderator applies a moderation action (BRQ-13 S2 steps 1-2): the
/// action type, the rule reference, the reason, then, where the type needs
/// them, the restriction kind, the duration in days and an evidence
/// reference, and a note that states what the action does. The caller owns
/// every value and every validation: this component only lays the fields
/// out, writes the errors the caller gives it and disables itself while
/// [busy]. The caller writes all texts in the interface language.
///
/// A field whose configuration is null is not shown. [typeOptions] with a
/// null [onTypeChanged] shows the chosen type as the only, fixed option (a
/// restore). Built from design-system fields; to be drawn in Figma.
class ModerationActionForm<T extends Object> extends StatelessWidget {
  const ModerationActionForm({
    required this.typeLabel,
    required this.typeOptions,
    required this.type,
    required this.ruleLabel,
    required this.ruleOptions,
    required this.rule,
    required this.onRuleChanged,
    required this.reasonLabel,
    required this.reasonController,
    this.onTypeChanged,
    this.typePlaceholder,
    this.rulePlaceholder,
    this.ruleRequired = true,
    this.ruleHelperText,
    this.ruleError,
    this.reasonRequired = true,
    this.reasonHelperText,
    this.reasonError,
    this.reasonMaxLength,
    this.restrictionLabel,
    this.restrictionOptions = const [],
    this.restriction,
    this.onRestrictionChanged,
    this.restrictionError,
    this.duration,
    this.evidence,
    this.authorityOrder,
    this.followUp,
    this.flag,
    this.noticeTitle,
    this.notice,
    this.errorTitle,
    this.errorMessage,
    this.busy = false,
    super.key,
  }) : assert(typeLabel != '', 'The type needs a label');

  final String typeLabel;
  final List<DsSelectOption<T>> typeOptions;
  final T? type;
  final ValueChanged<T?>? onTypeChanged;
  final String? typePlaceholder;

  final String ruleLabel;
  final List<DsSelectOption<String>> ruleOptions;
  final String? rule;
  final ValueChanged<String?> onRuleChanged;
  final String? rulePlaceholder;
  final bool ruleRequired;
  final String? ruleHelperText;
  final String? ruleError;

  final String reasonLabel;
  final TextEditingController reasonController;
  final bool reasonRequired;
  final String? reasonHelperText;
  final String? reasonError;
  final int? reasonMaxLength;

  /// The restriction kind of a restrict action; hidden when
  /// [restrictionOptions] is empty.
  final String? restrictionLabel;
  final List<DsSelectOption<String>> restrictionOptions;
  final String? restriction;
  final ValueChanged<String?>? onRestrictionChanged;
  final String? restrictionError;

  /// The duration in days of a restriction or a suspension.
  final ActionTextInput? duration;

  /// The evidence reference, for example a screenshot or a document.
  final ActionTextInput? evidence;

  /// The reference of an authority order (BRQ-13 A8).
  final ActionTextInput? authorityOrder;

  final ActionFollowUp? followUp;

  /// A checkbox after the duration; null shows none.
  final ActionFlag? flag;

  /// A note under the fields that states what the action does (the 24-hour
  /// cooling period of a ban, what a suspension does).
  final String? noticeTitle;
  final String? notice;

  /// A failure the server reported that no field owns.
  final String? errorTitle;
  final String? errorMessage;

  /// Disables every field while the request runs.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final availability = busy
        ? DsFieldAvailability.disabled
        : DsFieldAvailability.enabled;
    final errorMessage = this.errorMessage;
    final notice = this.notice;
    final duration = this.duration;
    final evidence = this.evidence;
    final authorityOrder = this.authorityOrder;
    final followUp = this.followUp;
    final flag = this.flag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        if (errorMessage != null)
          DsBanner(
            tone: DsBannerTone.error,
            title: errorTitle ?? errorMessage,
            message: errorTitle == null ? null : errorMessage,
          ),
        DsSelectField<T>(
          label: typeLabel,
          options: typeOptions,
          value: type,
          placeholder: typePlaceholder,
          required: true,
          onChanged: busy ? null : onTypeChanged,
          availability: onTypeChanged == null
              ? DsFieldAvailability.readOnly
              : availability,
        ),
        if (restrictionOptions.isNotEmpty)
          DsSelectField<String>(
            label: restrictionLabel ?? '',
            options: restrictionOptions,
            value: restriction,
            required: true,
            errorText: restrictionError,
            onChanged: busy ? null : onRestrictionChanged,
            availability: availability,
          ),
        if (duration != null) _TextInput(input: duration, busy: busy),
        if (flag != null)
          DsCheckbox(
            label: flag.label,
            description: flag.helperText,
            selection: flag.value
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            onChanged: flag.onChanged,
            availability: availability,
          ),
        DsSelectField<String>(
          label: ruleLabel,
          options: ruleOptions,
          value: rule,
          placeholder: rulePlaceholder,
          required: ruleRequired,
          helperText: ruleHelperText,
          errorText: ruleError,
          onChanged: busy ? null : onRuleChanged,
          availability: availability,
        ),
        DsTextArea(
          label: reasonLabel,
          controller: reasonController,
          required: reasonRequired,
          helperText: reasonHelperText,
          errorText: reasonError,
          maxLength: reasonMaxLength,
          availability: availability,
        ),
        if (evidence != null) _TextInput(input: evidence, busy: busy),
        if (authorityOrder != null)
          _TextInput(input: authorityOrder, busy: busy),
        if (followUp != null) ...[
          DsCheckbox(
            label: followUp.label,
            selection: followUp.value
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            onChanged: followUp.onChanged,
            availability: availability,
          ),
          if (followUp.value) _TextInput(input: followUp.duration, busy: busy),
        ],
        if (notice != null)
          DsBanner(
            title: noticeTitle ?? notice,
            message: noticeTitle == null ? null : notice,
          ),
      ],
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({required this.input, required this.busy});

  final ActionTextInput input;
  final bool busy;

  @override
  Widget build(BuildContext context) => DsTextField(
    label: input.label,
    required: input.required,
    controller: input.controller,
    helperText: input.helperText,
    errorText: input.errorText,
    maxLength: input.maxLength,
    keyboardType: input.digitsOnly ? TextInputType.number : null,
    inputFormatters: input.digitsOnly
        ? [FilteringTextInputFormatter.digitsOnly]
        : null,
    availability: busy
        ? DsFieldAvailability.disabled
        : DsFieldAvailability.enabled,
  );
}
