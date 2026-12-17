import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Figma property `Validation` of the input use cases.
enum InputValidation { none, error, success }

/// The knobs and sample texts shared by the input use cases. Sample texts
/// are catalogue content, not app text.
abstract final class InputKnobs {
  static const String shortLabel = 'Имя';
  static const String longLabel =
      'Как к вам обращаться участникам встречи и организатору';
  static const String placeholder = 'Введите имя';
  static const String helper = 'Так вас увидят другие участники';
  static const String error = 'Проверьте значение';
  static const String success = 'Номер подтверждён';
  static const String phoneLabel = 'Телефон';
  static const String phonePlaceholder = '777 000 00 00';
  static const String passwordLabel = 'Пароль';
  static const String passwordHelper = 'Минимум 8 символов';
  static const String numberLabel = 'Участники';
  static const String numberHelper = 'От 2 до 50 человек';
  static const String areaLabel = 'Описание встречи';
  static const String areaPlaceholder = 'Расскажи, что вы будете делать';
  static const String otpLabel = 'Код подтверждения';
  static const String otpHelper = 'Введите код из сообщения.';
  static const String resendLabel = 'Отправить повторно';
  static const String resendCooldown = 'Повторить через 00:30';
  static const String resendError = 'Не удалось отправить код.';
  static const String groupTitle = 'Данные формы';
  static const String groupDescription = 'Заполните обязательные поля.';
  static const String groupError = 'Исправьте ошибки перед продолжением.';

  /// The Figma `Label`, short or long.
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
