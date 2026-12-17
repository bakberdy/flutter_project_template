import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  Widget item({
    bool selected = false,
    VoidCallback? onPressed,
    DsBadge? badge,
    DsNavigationItemLayout layout = DsNavigationItemLayout.horizontal,
  }) => SizedBox(
    width: 64,
    child: DsNavigationItem(
      label: 'Пользователи',
      icon: DsIcons.person,
      selectedIcon: DsIcons.person,
      selected: selected,
      onPressed: onPressed,
      badge: badge,
      layout: layout,
      showLabel: false,
    ),
  );

  testWidgets('icon only, 64 × 48, label as accessible name and tooltip', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpDesktop(tester, item(onPressed: () => taps++));
    expect(find.text('Пользователи'), findsNothing);
    expect(find.byType(DsIcon), findsOneWidget);
    expect(find.byType(DsTooltip), findsOneWidget);
    expect(
      tester.getSize(find.byType(DsNavigationItem)),
      const Size(64, 48),
    );
    final icon = tester.getCenter(find.byType(DsIcon));
    expect(icon, tester.getCenter(find.byType(DsNavigationItem)));
    expect(find.bySemanticsLabel('Пользователи'), findsOneWidget);
    // The label is announced once: no tooltip on top of the name.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Пользователи')).tooltip,
      isEmpty,
    );
    await tester.tap(find.byType(DsNavigationItem));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('selected on Secondary Container; badge at the icon', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      item(
        selected: true,
        onPressed: () {},
        badge: const DsBadge.dot(
          size: DsBadgeSize.small,
          tone: DsBadgeTone.error,
          semanticLabel: 'Есть новое',
        ),
      ),
    );
    final scheme = DsTheme.light().colorScheme;
    final frame = tester.widget<DsActionFrame>(
      find.byType(DsActionFrame),
    );
    expect(frame.style.background, scheme.secondaryContainer);
    expect(frame.style.content, scheme.onSecondaryContainer);
    final badge = tester.getRect(find.byType(DsBadge));
    final icon = tester.getRect(find.byType(DsIcon));
    expect(badge.top, icon.top);
    expect(badge.right, icon.right);
    expect(find.bySemanticsLabel('Пользователи\nЕсть новое'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('vertical layout ignores showLabel', (tester) async {
    await pumpDesktop(
      tester,
      SizedBox(
        width: 80,
        child: item(
          onPressed: () {},
          layout: DsNavigationItemLayout.vertical,
        ),
      ),
    );
    expect(find.text('Пользователи'), findsOneWidget);
  });
}
