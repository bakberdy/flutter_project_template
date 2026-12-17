import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Navigation`: the navigation parts of page
/// `01 — Base · Shared` and the section link of `Product/Desktop/Header`,
/// one use case per Figma variant (`Interaction` is runtime state), with a
/// container-width knob on every use case. Tabs and navigation items start
/// at their variant and react to taps. Sample texts are catalogue content,
/// not app text.
abstract final class NavigationFolder {
  static const String name = 'Navigation';

  /// Families in the order of `component-catalog.md`, then the section
  /// link `Product/Desktop/Header` is built from.
  static const List<String> families = [
    'Tabs',
    'NavigationItem',
    'Breadcrumbs',
    'Stepper',
    'StepIndicator',
    'NavigationTab',
  ];

  static const List<String> tabLabels = [
    'Описание',
    'Участники',
    'Чат',
    'Фото',
    'Правила',
  ];

  static const String longTabLabel = 'Обсуждение встречи';

  static const String itemLabel = 'Лента';

  static const List<String> breadcrumbLabels = ['Главная', 'Встречи'];

  static const String currentPage = 'Походы';

  static const List<String> stepTitles = [
    'Данные',
    'Проверка',
    'Готово',
    'Шаг 4',
    'Шаг 5',
  ];

  static const String badgeLabel = 'Есть новое';

  /// `Selection` of the section link (`Shared/Tabs/Item`, Primary).
  static const Map<String, bool> navigationTabVariants = {
    'Unselected': false,
    'Selected': true,
  };

  /// Figma `Appearance` × `Layout` of `Shared/Tabs`.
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

  /// Figma `Active` of `Shared/Tabs` (and `Current` of the steppers, 0-based).
  static const Map<String, int> activeVariants = {
    'First': 0,
    'Second': 1,
    'Third': 2,
    'Fourth': 3,
    'Fifth': 4,
  };

  /// Figma `Layout` × `Selection` of `Shared/NavigationItem`.
  static const Map<String, (DsNavigationItemLayout, bool)> itemVariants = {
    'Horizontal Unselected': (DsNavigationItemLayout.horizontal, false),
    'Horizontal Selected': (DsNavigationItemLayout.horizontal, true),
    'Vertical Unselected': (DsNavigationItemLayout.vertical, false),
    'Vertical Selected': (DsNavigationItemLayout.vertical, true),
  };

  /// Figma `Layout` of `Shared/Breadcrumbs`.
  static const Map<String, DsBreadcrumbsLayout> breadcrumbsVariants = {
    'Full': DsBreadcrumbsLayout.full,
    'Collapsed': DsBreadcrumbsLayout.collapsed,
  };

  /// Figma `Orientation` × `Current` × `Validation` of `Shared/Stepper`.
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

  /// Figma `Current` of `Shared/StepIndicator` (0-based).
  static const Map<String, int> indicatorVariants = {'1': 0, '2': 1, '3': 2};

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _tabs(),
      _navigationItem(),
      _breadcrumbs(),
      _stepper(),
      _stepIndicator(),
      _navigationTab(),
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
      for (final MapEntry(key: variant, value: (layout, selected))
          in itemVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            final badge = _badge(context);
            final vertical = layout == DsNavigationItemLayout.vertical;
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: selected,
                builder: (context, value, onChanged) => SizedBox(
                  width: vertical ? DsSize.navigationRail : null,
                  child: DsNavigationItem(
                    label: itemLabel,
                    icon: DsIcons.feedOutline,
                    selectedIcon: DsIcons.feedFilled,
                    selected: value,
                    layout: layout,
                    badge: !badge
                        ? null
                        : vertical
                        ? const DsBadge.dot(
                            size: DsBadgeSize.small,
                            tone: DsBadgeTone.error,
                            semanticLabel: badgeLabel,
                          )
                        : const DsBadge.count(3),
                    onPressed: enabled ? () => onChanged(!value) : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _breadcrumbs() => WidgetbookComponent(
    name: 'Breadcrumbs',
    useCases: [
      for (final MapEntry(key: variant, value: layout)
          in breadcrumbsVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsBreadcrumbs(
              items: [
                for (final label in breadcrumbLabels)
                  DsBreadcrumb(label: label, onPressed: () {}),
              ],
              current: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Current',
                initialValue: currentPage,
              ),
              layout: layout,
            ),
          ),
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

  static WidgetbookComponent _navigationTab() => WidgetbookComponent(
    name: 'NavigationTab',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in navigationTabVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            final badge = _badge(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: selected,
                builder: (context, value, onChanged) => DsNavigationTab(
                  label: itemLabel,
                  selected: value,
                  badge: badge ? const DsBadge.count(3) : null,
                  onPressed: enabled ? () => onChanged(!value) : null,
                ),
              ),
            );
          },
        ),
    ],
  );
}
