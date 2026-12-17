import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _sections = [
  ('Очередь', DsIcons.warning),
  ('Пользователи', DsIcons.person),
  ('Встречи', DsIcons.plansOutline),
  ('Места', DsIcons.mapPin),
  ('Метрики', DsIcons.chart),
];

/// `Sidebar` Expanded and Compact (Story 209.3, UX-DR12). The images
/// are generated on Linux by the `Update Goldens` workflow.
void main() {
  usePackageAssets();

  Widget sidebar({required bool collapsed}) => SizedBox(
    height: 480,
    child: Sidebar(
      destinations: [
        for (final (i, (label, icon)) in _sections.indexed)
          DsNavigationDestination(
            label: label,
            icon: icon,
            selectedIcon: icon,
            badge: i == 0 ? const DsBadge.count(3) : null,
          ),
      ],
      selectedIndex: 0,
      onSelected: (_) {},
      brand: BrandConfig.adminAppName,
      sectionLabel: 'Разделы',
      collapsed: collapsed,
      semanticLabel: 'Разделы админки',
    ),
  );

  group('Sidebar goldens', () {
    testWidgets('expanded, light', (tester) async {
      await pumpProduct(tester, sidebar(collapsed: false), width: 264);
      await expectProductGolden(tester, 'sidebar_expanded_light');
    });
    testWidgets('expanded, dark', (tester) async {
      await pumpProduct(
        tester,
        sidebar(collapsed: false),
        width: 264,
        dark: true,
      );
      await expectProductGolden(tester, 'sidebar_expanded_dark');
    });
    testWidgets('compact, light', (tester) async {
      await pumpProduct(tester, sidebar(collapsed: true), width: 80);
      await expectProductGolden(tester, 'sidebar_compact_light');
    });
    testWidgets('compact, dark', (tester) async {
      await pumpProduct(
        tester,
        sidebar(collapsed: true),
        width: 80,
        dark: true,
      );
      await expectProductGolden(tester, 'sidebar_compact_dark');
    });
  });
}
