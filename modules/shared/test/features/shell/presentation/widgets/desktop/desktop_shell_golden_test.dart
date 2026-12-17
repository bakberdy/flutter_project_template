import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _destinations = [
  DsNavigationDestination(
    label: 'Лента',
    icon: DsIcons.feedOutline,
    selectedIcon: DsIcons.feedFilled,
  ),
  DsNavigationDestination(
    label: 'Мои встречи',
    icon: DsIcons.plansOutline,
    selectedIcon: DsIcons.plansFilled,
  ),
  DsNavigationDestination(
    label: 'Уведомления',
    icon: DsIcons.bell,
    selectedIcon: DsIcons.bell,
  ),
  DsNavigationDestination(
    label: 'Профиль',
    icon: DsIcons.profileOutline,
    selectedIcon: DsIcons.profileFilled,
  ),
];

/// `DesktopHeader` (signed in, guest) and `DesktopFooter`, light
/// and dark (deferred-work L194, L203). The images are generated and
/// compared on Linux only (see `flutter_test_config.dart`).
void main() {
  usePackageAssets();

  final languages = [
    for (final language in ['Русский', 'Қазақша', 'English'])
      DsMenuItem(
        label: language,
        selected: language == 'Русский',
        onSelected: () {},
      ),
  ];

  final signedIn = DesktopHeader(
    destinations: _destinations,
    selectedIndex: 0,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
    languageLabel: 'RU',
    languages: languages,
  );
  final guest = DesktopHeader(
    destinations: _destinations.take(3).toList(),
    selectedIndex: 0,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
    languageLabel: 'RU',
    languages: languages,
    signInLabel: 'Войти',
    onSignIn: () {},
  );
  final footer = DesktopFooter(
    tagline: 'Less scrolling. More living.',
    links: [
      for (final label in ['О проекте', 'Правила сообщества', 'Поддержка'])
        FooterLink(label: label, onPressed: () {}),
    ],
    copyright: '© 2026 ${BrandConfig.appName} · Алматы',
  );

  final cases = [
    ('desktop_header_signed_in', signedIn),
    ('desktop_header_guest', guest),
    ('desktop_footer', footer),
  ];

  group('desktop shell goldens', () {
    for (final (name, widget) in cases) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$name, $theme', (tester) async {
          await pumpProduct(tester, widget, width: 1280, dark: dark);
          await expectProductGolden(tester, '${name}_$theme');
        });
      }
    }
  });
}
