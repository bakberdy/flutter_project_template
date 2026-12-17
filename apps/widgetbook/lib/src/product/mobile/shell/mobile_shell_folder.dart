import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Mobile / Shell`: `Product/Mobile/BottomNavigation`,
/// `Product/Mobile/Header` and `Product/Mobile/Footer` of page
/// `06 — Product · Mobile`, one use case per Figma variant, each in a stage
/// with a container-width knob. Selection reacts to taps. Sample texts are
/// catalogue content, not app text.
abstract final class MobileShellFolder {
  static const String name = 'Shell';

  /// Families in catalogue order.
  static const List<String> families = [
    'BottomNavigation',
    'MobileHeader',
    'MobileFooter',
  ];

  /// Mobile stage widths: Figma 440, a common 390 and the narrowest 320.
  static const List<double> mobileWidths = [440, 390, 320];

  static const List<String> mainLabels = [
    'Лента',
    'Мои встречи',
    'Уведомления',
    'Профиль',
  ];

  static const String createLabel = 'Создать';

  static const String tagline = 'Less scrolling. More living.';

  static const String copyright = '© 2026 Example · Алматы';

  static const List<String> footerLinks = [
    'О проекте',
    'Правила сообщества',
    'Поддержка',
    'Пользовательское соглашение',
    'Политика конфиденциальности',
  ];

  static const String badgeLabel = 'Есть новое';

  static const String city = 'Алматы';

  static const String greeting = 'Добрый вечер, Баха';

  static const String searchLabel = 'Поиск';

  /// Figma `Active` of `Product/Mobile/BottomNavigation` (0-based).
  static const Map<String, int> bottomVariants = {
    'Feed': 0,
    'MyEvents': 1,
    'Notifications': 2,
    'Profile': 3,
  };

  /// Figma `Show Greeting` of `Product/Mobile/Header`.
  static const Map<String, bool> headerVariants = {
    'Logo': false,
    'Greeting': true,
  };

  /// `Product/Desktop/Footer` and `Product/Mobile/Footer` have no variants.
  static const List<String> footerVariants = ['Default'];

  static const DsBadge _dot = DsBadge.dot(
    size: DsBadgeSize.small,
    tone: DsBadgeTone.error,
    semanticLabel: badgeLabel,
  );

  /// Feed · My events · Notifications · Profile with the Figma icons.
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
      icon: DsIcons.plansOutline,
      selectedIcon: DsIcons.plansFilled,
      badge: badges ? _dot : null,
    ),
    DsNavigationDestination(
      label: mainLabels[2],
      icon: DsIcons.bell,
      selectedIcon: DsIcons.bell,
      badge: badges ? _dot : null,
    ),
    DsNavigationDestination(
      label: mainLabels[3],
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
    _mobileHeader(),
    _mobileFooter(),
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
            final create = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Create',
              initialValue: true,
            );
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
                  createLabel: create ? createLabel : null,
                  onCreate: create ? () {} : null,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _mobileHeader() => WidgetbookComponent(
    name: 'MobileHeader',
    useCases: [
      for (final MapEntry(key: variant, value: showGreeting)
          in headerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final showLogo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Logo',
              initialValue: true,
            );
            final cityText = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'City',
              initialValue: city,
            );
            final greetingText = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Greeting',
              initialValue: greeting,
            );
            final action = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Action',
            );
            return ActionStage(
              width: _width(context, mobileWidths),
              child: MobileHeader(
                showLogo: showLogo,
                greeting: showGreeting ? greetingText : null,
                city: cityText.isEmpty ? null : cityText,
                onCityPressed: () {},
                actions: [
                  if (action)
                    DsIconButton(
                      icon: DsIcons.search,
                      type: DsButtonType.text,
                      semanticLabel: searchLabel,
                      onPressed: () {},
                    ),
                ],
              ),
            );
          },
        ),
    ],
  );

  static List<FooterLink> _footerLinks() => [
    for (final label in footerLinks) FooterLink(label: label, onPressed: () {}),
  ];

  static WidgetbookComponent _mobileFooter() => WidgetbookComponent(
    name: 'MobileFooter',
    useCases: [
      for (final variant in footerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, mobileWidths),
            child: MobileFooter(
              tagline: tagline,
              links: _footerLinks(),
              copyright: copyright,
            ),
          ),
        ),
    ],
  );
}
