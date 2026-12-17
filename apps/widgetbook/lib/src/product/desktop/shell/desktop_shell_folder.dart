import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Shell`: `Product/Desktop/Sidebar`,
/// `Product/Desktop/AdminPageHeader`, `Product/Desktop/SectionNavigation`,
/// `Product/Desktop/Header` and `Product/Desktop/Footer` of page
/// `05 — Product · Desktop`, one use case per Figma variant, each in a
/// stage with a container-width knob. Selection reacts to taps. Sample
/// texts are catalogue content, not app text.
abstract final class DesktopShellFolder {
  static const String name = 'Shell';

  /// Families in catalogue order.
  static const List<String> families = [
    'Sidebar',
    'AdminPageHeader',
    'SectionNavigation',
    'DesktopHeader',
    'DesktopFooter',
  ];

  /// Desktop stage widths. The sidebar layout is a variant here: inside a
  /// stage the automatic window-width switch would not show both.
  static const List<double> desktopWidths = [1152, 720];

  /// Public web stage widths: Figma 1280 and the 1024 breakpoint of
  /// BRQ-12 S5.
  static const List<double> webWidths = [1280, 1024];

  static const List<String> mainLabels = [
    'Лента',
    'Мои встречи',
    'Уведомления',
    'Профиль',
  ];

  static const String createLabel = 'Создать';

  static const String signInLabel = 'Войти';

  static const List<String> languageNames = ['Русский', 'Қазақша', 'English'];

  /// Button labels of [languageNames] (Figma «RU» / «KZ» / «EN»).
  static const List<String> languageCodes = ['RU', 'KZ', 'EN'];

  static const String unreadLabel = '3 непрочитанных';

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

  static const String brand = 'Example Admin';

  static const String sectionLabel = 'Разделы';

  static const String accountLabel = 'Модерация';

  static const String queueBadgeLabel = '3 новых';

  static const List<String> adminLabels = [
    'Очередь',
    'Пользователи',
    'Встречи',
    'Места',
    'Метрики',
    'Инциденты',
  ];

  static const List<DsIcons> adminIcons = [
    DsIcons.warning,
    DsIcons.person,
    DsIcons.plansOutline,
    DsIcons.mapPin,
    DsIcons.chart,
    DsIcons.error,
  ];

  /// Figma `Show Sign In` of `Product/Desktop/Header`: a guest (BRQ-12 S5)
  /// sees «Войти» instead of Profile.
  static const Map<String, bool> desktopHeaderVariants = {
    'Signed in': false,
    'Guest': true,
  };

  /// `Product/Desktop/Footer` and `Product/Mobile/Footer` have no variants.
  static const List<String> footerVariants = ['Default'];

  /// Figma `Layout` of `Product/Desktop/Sidebar` (collapsed).
  static const Map<String, bool> sidebarVariants = {
    'Expanded': false,
    'Compact': true,
  };

  /// `Product/Desktop/AdminPageHeader`: a section's main page and a page
  /// opened from it (Figma `Show Back`).
  static const Map<String, bool> pageHeaderVariants = {
    'Section page': false,
    'Child page': true,
  };

  static const List<String> sectionNavigationVariants = ['Default'];

  static const String pageTitle = 'Метрики';

  static const String pageDescription =
      'Показатели явки за период. Только суммы, без имён и телефонов.';

  static const String pageNote = 'Пересчитано 11.12.2026 08:30';

  static const String refreshLabel = 'Обновить';

  static const String exportLabel = 'Экспорт';

  static const String addLabel = 'Добавить';

  static const String draftLabel = 'Черновик';

  static const String backLabel = 'Очередь модерации';

  static const String screensLabel = 'Экраны метрик';

  static const List<String> screenLabels = [
    'Метрики',
    'Воронка',
    'Пользователи из Казахстана',
  ];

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
    _sidebar(),
    _pageHeader(),
    _sectionNavigation(),
    _desktopHeader(),
    _desktopFooter(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _sidebar() => WidgetbookComponent(
    name: 'Sidebar',
    useCases: [
      for (final MapEntry(key: variant, value: compact)
          in sidebarVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, desktopWidths),
            child: SizedBox(
              height: 720,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionValueHost<bool>(
                    initialValue: compact,
                    builder: (context, collapsed, onCollapsedChanged) =>
                        SelectionValueHost<int>(
                          initialValue: 0,
                          builder: (context, value, onChanged) => Sidebar(
                            destinations: [
                              for (final (i, label) in adminLabels.indexed)
                                DsNavigationDestination(
                                  label: label,
                                  icon: adminIcons[i],
                                  selectedIcon: adminIcons[i],
                                  badge: i == 0
                                      ? const DsBadge.count(
                                          3,
                                          semanticLabel: queueBadgeLabel,
                                        )
                                      : null,
                                ),
                            ],
                            selectedIndex: value,
                            onSelected: onChanged,
                            brand: brand,
                            sectionLabel: sectionLabel,
                            collapsed: collapsed,
                            onCollapsedChanged: onCollapsedChanged,
                            footerBuilder: (context, compact) =>
                                DsNavigationItem(
                                  label: accountLabel,
                                  icon: DsIcons.settings,
                                  selectedIcon: DsIcons.settings,
                                  selected: false,
                                  showLabel: !compact,
                                  onPressed: () {},
                                ),
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  static SectionNavigation _screens(
    int selected,
    ValueChanged<int> onChanged,
  ) => SectionNavigation(
    semanticLabel: screensLabel,
    selectedIndex: selected,
    links: [
      for (final (i, label) in screenLabels.indexed)
        SectionLink(label: label, onPressed: () => onChanged(i)),
    ],
  );

  static WidgetbookComponent _pageHeader() => WidgetbookComponent(
    name: 'AdminPageHeader',
    useCases: [
      for (final MapEntry(key: variant, value: child)
          in pageHeaderVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, desktopWidths),
            child: SelectionValueHost<int>(
              initialValue: 0,
              builder: (context, value, onChanged) => AdminPageHeader(
                title: pageTitle,
                description: pageDescription,
                note: child ? null : pageNote,
                recordCount: child ? 3 : null,
                labels: [
                  if (child) const DsStatusLabel(label: draftLabel),
                ],
                onBack: child ? () {} : null,
                backLabel: child ? backLabel : null,
                navigation: child ? null : _screens(value, onChanged),
                actions: [
                  DsButton(
                    label: refreshLabel,
                    type: DsButtonType.text,
                    onPressed: () {},
                  ),
                  DsButton(
                    label: exportLabel,
                    type: DsButtonType.outlined,
                    onPressed: () {},
                  ),
                  DsButton(label: addLabel, onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _sectionNavigation() => WidgetbookComponent(
    name: 'SectionNavigation',
    useCases: [
      for (final variant in sectionNavigationVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, desktopWidths),
            child: SelectionValueHost<int>(
              initialValue: 0,
              builder: (context, value, onChanged) =>
                  _screens(value, onChanged),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _desktopHeader() => WidgetbookComponent(
    name: 'DesktopHeader',
    useCases: [
      for (final MapEntry(key: variant, value: guest)
          in desktopHeaderVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final create = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Create Action',
              initialValue: true,
            );
            final badge = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Badge',
              initialValue: !guest,
            );
            final all = mainDestinations(badges: false);
            return ActionStage(
              width: _width(context, webWidths),
              child: SelectionValueHost<int>(
                // Per variant: the guest has fewer destinations, so a
                // selection must not carry over from another use case.
                key: ValueKey(variant),
                initialValue: 0,
                builder: (context, value, onChanged) => SelectionValueHost<int>(
                  key: ValueKey('$variant language'),
                  initialValue: 0,
                  builder: (context, language, onLanguage) => DesktopHeader(
                    destinations: [
                      all[0],
                      all[1],
                      DsNavigationDestination(
                        label: all[2].label,
                        icon: all[2].icon,
                        selectedIcon: all[2].selectedIcon,
                        badge: badge
                            ? const DsBadge.count(
                                3,
                                semanticLabel: unreadLabel,
                              )
                            : null,
                      ),
                      if (!guest) all[3],
                    ],
                    selectedIndex: value,
                    onSelected: onChanged,
                    createLabel: create ? createLabel : null,
                    onCreate: create ? () {} : null,
                    languageLabel: languageCodes[language],
                    languages: [
                      for (final (i, name) in languageNames.indexed)
                        DsMenuItem(
                          label: name,
                          selected: i == language,
                          onSelected: () => onLanguage(i),
                        ),
                    ],
                    signInLabel: guest ? signInLabel : null,
                    onSignIn: guest ? () {} : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static List<FooterLink> _footerLinks() => [
    for (final label in footerLinks) FooterLink(label: label, onPressed: () {}),
  ];

  static WidgetbookComponent _desktopFooter() => WidgetbookComponent(
    name: 'DesktopFooter',
    useCases: [
      for (final variant in footerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, webWidths),
            child: DesktopFooter(
              tagline: tagline,
              links: _footerLinks(),
              copyright: copyright,
            ),
          ),
        ),
    ],
  );
}
