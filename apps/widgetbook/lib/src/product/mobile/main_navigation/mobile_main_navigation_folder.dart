import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Mobile / Main navigation`: the bottom navigation, one use case per
/// variant, in a stage with a container-width knob, and the main shell's
/// layout in the windows that pick the bar or the rail. Selection reacts to
/// taps. Sample texts are catalogue content, not app text.
abstract final class MobileMainNavigationFolder {
  static const String name = 'Main navigation';

  /// Families in catalogue order.
  static const List<String> families = [
    'BottomNavigation',
    'MainNavigationLayout',
  ];

  /// The windows the layout is shown in: a phone in portrait (bottom bar),
  /// a phone in landscape and a tablet in portrait (rail).
  static const Map<String, Size> layoutWindows = {
    'Phone': Size(360, 640),
    'Phone landscape': Size(640, 360),
    'Tablet': Size(768, 640),
  };

  static const String layoutBody = 'Screen content';

  /// Mobile stage widths: a wide phone (440), a common one (390) and the
  /// narrowest (320).
  static const List<double> mobileWidths = [440, 390, 320];

  static const List<String> mainLabels = ['Home', 'Alerts', 'Profile'];

  static const String badgeLabel = 'Has updates';

  /// The selected destination of the bottom navigation (0-based).
  static const Map<String, int> bottomVariants = {
    'Home': 0,
    'Alerts': 1,
    'Profile': 2,
  };

  static const DsBadge _dot = DsBadge.dot(
    size: DsBadgeSize.small,
    tone: DsBadgeTone.error,
    semanticLabel: badgeLabel,
  );

  /// Home · Alerts · Profile destinations.
  static List<DsNavigationDestination> mainDestinations({
    required bool badges,
  }) => [
    DsNavigationDestination(
      label: mainLabels[0],
      icon: DsIcons.feedOutline,
      selectedIcon: DsIcons.feedFilled,
    ),
    DsNavigationDestination(
      label: mainLabels[1],
      icon: DsIcons.bell,
      selectedIcon: DsIcons.bell,
      badge: badges ? _dot : null,
    ),
    DsNavigationDestination(
      label: mainLabels[2],
      icon: DsIcons.profileOutline,
      selectedIcon: DsIcons.profileFilled,
    ),
  ];

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [
    _bottomNavigation(),
    _layout(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _bottomNavigation() => WidgetbookComponent(
    name: 'BottomNavigation',
    useCases: [
      for (final MapEntry(key: variant, value: index) in bottomVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final badges = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Badges',
              initialValue: true,
            );
            return ActionStage(
              width: _width(context, mobileWidths),
              child: SelectionValueHost<int>(
                key: ValueKey(variant),
                initialValue: index,
                builder: (context, value, onChanged) => BottomNavigation(
                  destinations: mainDestinations(badges: badges),
                  selectedIndex: value,
                  onSelected: onChanged,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _layout() => WidgetbookComponent(
    name: 'MainNavigationLayout',
    useCases: [
      for (final MapEntry(key: variant, value: window) in layoutWindows.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: window.width,
            child: SizedBox(
              height: window.height,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(size: window),
                child: SelectionValueHost<int>(
                  key: ValueKey(variant),
                  initialValue: 0,
                  builder: (context, value, onChanged) => MainNavigationLayout(
                    destinations: mainDestinations(badges: true),
                    selectedIndex: value,
                    onSelected: onChanged,
                    body: const Center(child: Text(layoutBody)),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
