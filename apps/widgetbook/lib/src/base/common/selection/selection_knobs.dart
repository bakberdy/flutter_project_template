import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The knobs and sample texts shared by the selection use cases. Sample
/// texts are catalogue content, not app text.
abstract final class SelectionKnobs {
  static const String shortLabel = 'Получать уведомления';
  static const String longLabel =
      'Получать уведомления о новых встречах рядом со мной и об изменениях '
      'в расписании встреч, на которые я записан';
  static const String description = 'Дополнительное пояснение';
  static const String semanticLabel = 'Выбрать строку';
  static const String chipLabel = 'Категория';
  static const String longChipLabel =
      'Настольные игры и интеллектуальные развлечения';
  static const String assistLabel = 'Поделиться';
  static const String inputLabel = 'Походы';
  static const String groupTitle = 'Название фильтра';
  static const String groupHelper = 'Дополнительное пояснение';
  static const List<String> groupOptions = ['Спорт', 'Кино', 'Настолки'];
  static const List<String> segmentLabels = [
    'Список',
    'Карта',
    'Календарь',
    'Неделя',
    'Месяц',
  ];
  static const List<DsIcons> segmentIcons = [
    DsIcons.menu,
    DsIcons.mapPin,
    DsIcons.plansOutline,
    DsIcons.clock,
    DsIcons.chart,
  ];

  /// Figma `Label` of Checkbox, Radio and Switch: short, long or off.
  static String? controlLabel(BuildContext context) =>
      context.knobs.objectOrNull.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Label length',
        options: const [shortLabel, longLabel],
        initialOption: shortLabel,
        labelBuilder: (value) => value == shortLabel ? 'Short' : 'Long',
      );

  /// Figma `Show Description`.
  static String? descriptionOf(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Show description') ? description : null;

  /// Figma `Label` of a chip, short or long.
  static String chipText(BuildContext context, String short) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Label length',
        options: [short, longChipLabel],
        labelBuilder: (value) => value == short ? 'Short' : 'Long',
      );

  /// Figma `Availability` of Checkbox, Radio and Switch.
  static DsFieldAvailability availability(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Availability',
        options: DsFieldAvailability.values,
        labelBuilder: (value) => value.name,
      );

  /// Figma `Availability` of the chips and the segmented control.
  static bool enabled(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Enabled', initialValue: true);

  static bool flag(BuildContext context, String label) =>
      context.knobs.boolean(label: label);

  /// Number of segments (`Show Tab 4`, `Show Tab 5`), at least [minimum].
  static int segmentCount(BuildContext context, int minimum) {
    final count = context.knobs.object.segmented(
      // Widgetbook knob name. hardcoded-ui-text: allow
      label: 'Segments',
      options: const [2, 3, 4, 5],
      initialOption: 3,
      labelBuilder: (value) => '$value',
    );
    return count < minimum ? minimum : count;
  }
}
