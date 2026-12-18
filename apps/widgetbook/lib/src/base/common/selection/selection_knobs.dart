import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The knobs and sample texts shared by the selection use cases. Sample
/// texts are catalogue content, not app text.
abstract final class SelectionKnobs {
  static const String shortLabel = 'Receive notifications';
  static const String longLabel =
      'Receive notifications about new orders near me and about changes to '
      'the orders I have placed';
  static const String description = 'Additional explanation';
  static const String semanticLabel = 'Select row';
  static const String chipLabel = 'Category';
  static const String longChipLabel =
      'Board games and other indoor activities for everyone';
  static const String assistLabel = 'Share';
  static const String inputLabel = 'Books';
  static const String groupTitle = 'Filter name';
  static const String groupHelper = 'Additional explanation';
  static const List<String> groupOptions = ['Sports', 'Movies', 'Games'];
  static const List<String> segmentLabels = [
    'List',
    'Map',
    'Calendar',
    'Week',
    'Month',
  ];
  static const List<DsIcons> segmentIcons = [
    DsIcons.menu,
    DsIcons.mapPin,
    DsIcons.plansOutline,
    DsIcons.clock,
    DsIcons.chart,
  ];

  /// The label of Checkbox, Radio and Switch: short, long or off.
  static String? controlLabel(BuildContext context) =>
      context.knobs.objectOrNull.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Label length',
        options: const [shortLabel, longLabel],
        initialOption: shortLabel,
        labelBuilder: (value) => value == shortLabel ? 'Short' : 'Long',
      );

  /// Whether the description shows.
  static String? descriptionOf(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Show description') ? description : null;

  /// The label of a chip, short or long.
  static String chipText(BuildContext context, String short) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Label length',
        options: [short, longChipLabel],
        labelBuilder: (value) => value == short ? 'Short' : 'Long',
      );

  /// The availability of Checkbox, Radio and Switch.
  static DsFieldAvailability availability(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Availability',
        options: DsFieldAvailability.values,
        labelBuilder: (value) => value.name,
      );

  /// The availability of the chips and the segmented control.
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
