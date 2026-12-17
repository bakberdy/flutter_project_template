import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../../../../../support/shell_harness.dart';

const _dot = DsBadge.dot(
  size: DsBadgeSize.small,
  tone: DsBadgeTone.error,
  semanticLabel: 'Есть новое',
);

const _tabs = ['feed', 'my_events', 'notifications', 'profile'];

/// `BottomNavigation` with each tab active and ⊕, and
/// `MobileHeader`, in light and dark (story 112.4, UX-DR11). The
/// images are generated and compared on Linux only (see
/// `flutter_test_config.dart`).
void main() {
  usePackageAssets();

  group('BottomNavigation goldens', () {
    for (final (index, tab) in _tabs.indexed) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$tab active, ⊕, $theme', (tester) async {
          await pumpProduct(tester, _Bar(index), width: 440, dark: dark);
          await expectProductGolden(
            tester,
            'bottom_navigation_${tab}_$theme',
          );
        });
      }
    }
  });

  group('MobileHeader goldens', () {
    const logo = MobileHeader(city: 'Алматы');
    final greeting = MobileHeader(
      showLogo: false,
      greeting: 'Добрый вечер, Баха',
      city: 'Алматы',
      onCityPressed: () {},
      actions: [
        DsIconButton(
          icon: DsIcons.bell,
          semanticLabel: 'Уведомления',
          type: DsButtonType.text,
          onPressed: () {},
        ),
      ],
    );

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('logo and city, $theme', (tester) async {
        await pumpProduct(tester, logo, width: 440, dark: dark);
        await expectProductGolden(tester, 'mobile_header_logo_$theme');
      });

      testWidgets('greeting, city button and action, $theme', (tester) async {
        await pumpProduct(tester, greeting, width: 440, dark: dark);
        await expectProductGolden(tester, 'mobile_header_greeting_$theme');
      });
    }
  });
}

/// The bottom navigation with [selected] active, a count badge on My events
/// and a dot on notifications.
class _Bar extends StatelessWidget {
  const _Bar(this.selected);

  final int selected;

  @override
  Widget build(BuildContext context) => BottomNavigation(
    destinations: mainDestinations(
      eventsBadge: const DsBadge.count(3),
      notificationsBadge: _dot,
    ),
    selectedIndex: selected,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
  );
}
