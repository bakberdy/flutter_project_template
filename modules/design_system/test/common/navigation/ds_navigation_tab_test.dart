import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  final theme = DsTheme.light();
  final tab = find.byType(DsNavigationTab);

  Color? labelColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color;

  testWidgets('selected: Primary label, 2 dp indicator, 48 high, hugs', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      DsNavigationTab(label: 'Лента', selected: true, onPressed: () {}),
    );
    expect(tester.getSize(tab).height, 48);
    expect(
      tester.getSize(tab).width,
      tester.getSize(find.text('Лента')).width + 32,
    );
    expect(labelColor(tester, 'Лента'), theme.colorScheme.primary);
    final indicator = find.descendant(
      of: tab,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == theme.colorScheme.primary,
      ),
    );
    expect(indicator, findsOneWidget);
    expect(tester.getSize(indicator).height, 2);
  });

  testWidgets('unselected: On Surface Variant, no indicator; badge after', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      DsNavigationTab(
        label: 'Уведомления',
        selected: false,
        onPressed: () {},
        badge: const DsBadge.count(3, semanticLabel: '3 новых'),
      ),
    );
    expect(
      labelColor(tester, 'Уведомления'),
      theme.colorScheme.onSurfaceVariant,
    );
    expect(
      tester.getTopLeft(find.byType(DsBadge)).dx,
      greaterThan(tester.getTopRight(find.text('Уведомления')).dx),
    );
  });

  testWidgets('link with the selected state, not a tab; re-tap reports', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpDesktop(
      tester,
      DsNavigationTab(
        label: 'Лента',
        selected: true,
        onPressed: () => taps++,
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Лента'));
    expect(node, isSemantics(isLink: true, isSelected: true, label: 'Лента'));
    expect(node.role, isNot(SemanticsRole.tab));
    await tester.tap(tab);
    await tester.tap(tab);
    expect(taps, 2);
    handle.dispose();
  });

  testWidgets('disabled: disabled colour, not enabled, no tap action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      const DsNavigationTab(
        label: 'Лента',
        selected: false,
        onPressed: null,
      ),
    );
    await tester.tap(tab, warnIfMissed: false);
    expect(tester.takeException(), isNull);
    expect(
      labelColor(tester, 'Лента'),
      theme.colorScheme.onSurface.withValues(
        alpha: DsState.disabledContent,
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Лента'));
    expect(
      node,
      isSemantics(
        label: 'Лента',
        isLink: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });
}
