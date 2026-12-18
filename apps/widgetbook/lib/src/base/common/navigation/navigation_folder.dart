import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Navigation`: tabs, the navigation item, steppers and the
/// step indicator, one use case per variant, with a container-width knob on
/// every use case. Tabs and navigation items start at their variant and
/// react to taps. Sample texts are catalogue content, not app text.
abstract final class NavigationFolder {
  static const String name = 'Navigation';

  static const List<String> families = [
    'Tabs',
    'NavigationItem',
    'Stepper',
    'StepIndicator',
  ];

  static const List<String> tabLabels = [
    'Overview',
    'Orders',
    'Messages',
    'Photos',
    'Rules',
  ];

  static const String longTabLabel = 'Discussion of the order';

  static const String itemLabel = 'Home';

  static const List<String> stepTitles = [
    'Details',
    'Review',
    'Done',
    'Step 4',
    'Step 5',
  ];

  static const String badgeLabel = 'Has updates';

  /// The tabs' `appearance` × `layout`.
  static const Map<String, (DsTabsAppearance, DsTabsLayout)> tabsAppearances = {
    'Primary Fixed': (DsTabsAppearance.primary, DsTabsLayout.fixed),
    'Primary Scrollable': (
      DsTabsAppearance.primary,
      DsTabsLayout.scrollable,
    ),
    'Filled Fixed': (DsTabsAppearance.filled, DsTabsLayout.fixed),
    'Filled Scrollable': (
      DsTabsAppearance.filled,
      DsTabsLayout.scrollable,
    ),
  };

  /// The active tab (and the current step of the steppers), 0-based.
  static const Map<String, int> activeVariants = {
    'First': 0,
    'Second': 1,
    'Third': 2,
    'Fourth': 3,
    'Fifth': 4,
  };

  /// The `selected` state of `DsNavigationItem`.
  static const Map<String, bool> itemVariants = {
    'Unselected': false,
    'Selected': true,
  };

  /// The stepper's orientation × current step × error state.
  static const Map<String, (DsStepperOrientation, int, bool)> stepperVariants =
      {
        'Horizontal 1': (DsStepperOrientation.horizontal, 0, false),
        'Horizontal 2': (DsStepperOrientation.horizontal, 1, false),
        'Horizontal 3': (DsStepperOrientation.horizontal, 2, false),
        'Horizontal 2 Error': (DsStepperOrientation.horizontal, 1, true),
        'Vertical 1': (DsStepperOrientation.vertical, 0, false),
        'Vertical 2': (DsStepperOrientation.vertical, 1, false),
        'Vertical 3': (DsStepperOrientation.vertical, 2, false),
      };

  /// The current step of the step indicator, 0-based.
  static const Map<String, int> indicatorVariants = {'1': 0, '2': 1, '3': 2};

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _tabs(),
      _navigationItem(),
      _stepper(),
      _stepIndicator(),
    ],
  );

  /// Number of tabs or steps: 2 to 5, at least enough to hold the
  /// variant's active / current item ([current], 0-based); starts at 3.
  static int _count(BuildContext context, int current) {
    final min = current + 1 < 2 ? 2 : current + 1;
    return context.knobs.object.dropdown(
      // Widgetbook knob name. hardcoded-ui-text: allow
      label: 'Count',
      options: [for (var i = min; i <= 5; i++) i],
      initialOption: 3 < min ? min : 3,
      labelBuilder: (value) => '$value',
    );
  }

  static bool _badge(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Show Badge');

  static WidgetbookComponent _tabs() => WidgetbookComponent(
    name: 'Tabs',
    useCases: [
      for (final MapEntry(key: look, value: (appearance, layout))
          in tabsAppearances.entries)
        for (final MapEntry(key: active, value: index)
            in activeVariants.entries)
          WidgetbookUseCase(
            name: '$look $active',
            builder: (context) {
              final count = _count(context, index);
              final long = context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Long labels',
              );
              final icons = context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show Icon',
              );
              final badge = _badge(context);
              final disabledLast = context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Disable last tab',
              );
              return ActionStage(
                width: ActionKnobs.width(context),
                child: SelectionValueHost<int>(
                  initialValue: index,
                  builder: (context, value, onChanged) => DsTabs(
                    tabs: [
                      for (var i = 0; i < count; i++)
                        DsTab(
                          label: long ? '$longTabLabel ${i + 1}' : tabLabels[i],
                          icon: icons ? DsIcons.feedOutline : null,
                          badge: badge && i == 1
                              ? const DsBadge.dot(
                                  size: DsBadgeSize.small,
                                  tone: DsBadgeTone.error,
                                  semanticLabel: badgeLabel,
                                )
                              : null,
                          enabled: !(disabledLast && i == count - 1),
                        ),
                    ],
                    selectedIndex: value < count ? value : 0,
                    appearance: appearance,
                    layout: layout,
                    onChanged: onChanged,
                  ),
                ),
              );
            },
          ),
    ],
  );

  static WidgetbookComponent _navigationItem() => WidgetbookComponent(
    name: 'NavigationItem',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in itemVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            final badge = _badge(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: selected,
                builder: (context, value, onChanged) => SizedBox(
                  width: DsSize.navigationItemMinWidth,
                  child: DsNavigationItem(
                    label: itemLabel,
                    icon: DsIcons.feedOutline,
                    selectedIcon: DsIcons.feedFilled,
                    selected: value,
                    badge: badge
                        ? const DsBadge.dot(
                            size: DsBadgeSize.small,
                            tone: DsBadgeTone.error,
                            semanticLabel: badgeLabel,
                          )
                        : null,
                    onPressed: enabled ? () => onChanged(!value) : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _stepper() => WidgetbookComponent(
    name: 'Stepper',
    useCases: [
      for (final MapEntry(key: variant, value: (orientation, current, error))
          in stepperVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final count = _count(context, current);
            final errorText = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Error text',
            );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsStepper(
                steps: [
                  for (var i = 0; i < count; i++) DsStep(title: stepTitles[i]),
                ],
                currentIndex: current,
                orientation: orientation,
                hasError: error,
                errorText: errorText,
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _stepIndicator() => WidgetbookComponent(
    name: 'StepIndicator',
    useCases: [
      for (final MapEntry(key: variant, value: current)
          in indicatorVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsStepIndicator(
              count: _count(context, current),
              currentIndex: current,
            ),
          ),
        ),
    ],
  );
}
