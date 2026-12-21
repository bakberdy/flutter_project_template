import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Navigation`: the pagination and the navigation rail of
/// wide and short windows, one use case per variant.
abstract final class MobileNavigationFolder {
  static const String name = 'Navigation';

  /// Families in catalogue order.
  static const List<String> families = [
    'Pagination',
    'NavigationRail',
  ];

  /// The pagination position × async state (0-based page of 12).
  static const Map<String, (int, bool)> paginationVariants = {
    'First': (0, false),
    'Middle': (5, false),
    'Last': (11, false),
    'Loading': (5, true),
  };

  static const int pageCount = 12;

  /// The selected destination of the navigation rail (0-based).
  static const Map<String, int> railVariants = {
    'Home': 0,
    'Alerts': 1,
    'Profile': 2,
  };

  static const List<String> railLabels = ['Home', 'Alerts', 'Profile'];

  static const String railSemanticLabel = 'Main navigation';

  static const String badgeLabel = 'Has updates';

  /// Height of the stage the rail stands in: a phone in landscape.
  static const double railStageHeight = 360;

  static List<WidgetbookComponent> components() => [
    _pagination(),
    _navigationRail(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _pagination() => WidgetbookComponent(
    name: 'Pagination',
    useCases: [
      for (final MapEntry(key: variant, value: (index, loading))
          in paginationVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int>(
                initialValue: index,
                builder: (context, value, onChanged) => DsPagination(
                  currentIndex: value,
                  pageCount: pageCount,
                  onChanged: onChanged,
                  loading: loading,
                  enabled: enabled,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _navigationRail() => WidgetbookComponent(
    name: 'NavigationRail',
    useCases: [
      for (final MapEntry(key: variant, value: index) in railVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final badges = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Badges',
              initialValue: true,
            );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SizedBox(
                height: railStageHeight,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SelectionValueHost<int>(
                    key: ValueKey(variant),
                    initialValue: index,
                    builder: (context, value, onChanged) => DsNavigationRail(
                      destinations: [
                        DsNavigationDestination(
                          label: railLabels[0],
                          icon: DsIcons.feedOutline,
                          selectedIcon: DsIcons.feedFilled,
                        ),
                        DsNavigationDestination(
                          label: railLabels[1],
                          icon: DsIcons.bell,
                          selectedIcon: DsIcons.bell,
                          badge: badges
                              ? const DsBadge.dot(
                                  size: DsBadgeSize.small,
                                  tone: DsBadgeTone.error,
                                  semanticLabel: badgeLabel,
                                )
                              : null,
                        ),
                        DsNavigationDestination(
                          label: railLabels[2],
                          icon: DsIcons.profileOutline,
                          selectedIcon: DsIcons.profileFilled,
                        ),
                      ],
                      selectedIndex: value,
                      onSelected: onChanged,
                      semanticLabel: railSemanticLabel,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );
}
