import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The validation state shown by the input use cases.
enum InputValidation { none, error, success }

/// The knobs and sample texts shared by the input use cases. Sample texts
/// are catalogue content, not app text.
abstract final class InputKnobs {
  static const String shortLabel = 'Name';
  static const String longLabel =
      'How other people should address you in messages and in the app';
  static const String placeholder = 'Enter a name';
  static const String helper = 'This is how others will see you';
  static const String error = 'Check the value';
  static const String success = 'Number confirmed';
  static const String phoneLabel = 'Phone';
  static const String phonePlaceholder = '777 000 00 00';
  static const String passwordLabel = 'Password';
  static const String passwordHelper = 'At least 8 characters';
  static const String numberLabel = 'Quantity';
  static const String numberHelper = 'From 2 to 50';
  static const String areaLabel = 'Description';
  static const String areaPlaceholder = 'Describe the item';
  static const String otpLabel = 'Verification code';
  static const String otpHelper = 'Enter the code from the message.';
  static const String resendLabel = 'Send again';
  static const String resendCooldown = 'Resend in 00:30';
  static const String resendError = 'Could not send the code.';
  static const String groupTitle = 'Form details';
  static const String groupDescription = 'Fill in the required fields.';
  static const String groupError = 'Fix the errors before continuing.';

  /// The label, short or long.
  static String label(BuildContext context, [String short = shortLabel]) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Label length',
        options: [short, longLabel],
        labelBuilder: (value) => value == short ? 'Short' : 'Long',
      );

  static DsFieldAvailability availability(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Availability',
        options: DsFieldAvailability.values,
        labelBuilder: (value) => value.name,
      );

  static InputValidation validation(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Validation',
        options: InputValidation.values,
        labelBuilder: (value) => value.name,
      );

  static bool required(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Required');

  static bool flag(BuildContext context, String label) =>
      context.knobs.boolean(label: label);

  /// The error message of [validation].
  static String? errorOf(InputValidation validation) =>
      validation == InputValidation.error ? error : null;

  /// The success message of [validation].
  static String? successOf(InputValidation validation) =>
      validation == InputValidation.success ? success : null;
}
