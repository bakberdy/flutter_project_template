import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility_guidelines.dart';
import '../../support/app_harness.dart';

const _destinations = [
  DsNavigationDestination(
    label: 'Home',
    icon: DsIcons.feedOutline,
    selectedIcon: DsIcons.feedFilled,
  ),
  DsNavigationDestination(
    label: 'Alerts',
    icon: DsIcons.bell,
    selectedIcon: DsIcons.bell,
    badge: DsBadge.dot(semanticLabel: 'Has updates'),
  ),
  DsNavigationDestination(
    label: 'Profile',
    icon: DsIcons.profileOutline,
    selectedIcon: DsIcons.profileFilled,
    enabled: false,
  ),
];

Future<List<int>> _pumpRail(
  WidgetTester tester, {
  Size size = const Size(1024, 768),
  double textScale = 1,
  int? selectedIndex = 0,
}) async {
  final taps = <int>[];
  await pumpApp(
    tester,
    Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsNavigationRail(
          destinations: _destinations,
          selectedIndex: selectedIndex,
          onSelected: taps.add,
          semanticLabel: 'Main navigation',
        ),
        const Expanded(child: SizedBox.shrink()),
      ],
    ),
    size: size,
    textScale: textScale,
    align: false,
  );
  return taps;
}

void main() {
  testWidgets('is 96 wide and stacks the destinations from the top', (
    tester,
  ) async {
    await _pumpRail(tester);
    expect(
      tester.getSize(find.byType(DsNavigationRail)).width,
      DsSize.navigationRailWidth,
    );
    final home = tester.getCenter(find.text('Home'));
    final alerts = tester.getCenter(find.text('Alerts'));
    expect(alerts.dy, greaterThan(home.dy));
    expect(home.dy, lessThan(200));
  });

  testWidgets('reports taps, also on the selected item', (tester) async {
    final taps = await _pumpRail(tester);
    await tester.tap(find.text('Alerts'));
    await tester.tap(find.text('Home'));
    expect(taps, [1, 0]);
  });

  testWidgets('a disabled destination is not tappable', (tester) async {
    final taps = await _pumpRail(tester);
    await tester.tap(find.text('Profile'), warnIfMissed: false);
    expect(taps, isEmpty);
  });

  testWidgets('scrolls without overflow in a short window at large text', (
    tester,
  ) async {
    await _pumpRail(tester, size: const Size(800, 200), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('↓ moves focus to the next item', (tester) async {
    await _pumpRail(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final first = FocusManager.instance.primaryFocus;
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(FocusManager.instance.primaryFocus, isNot(first));
  });

  testWidgets('is a named navigation group for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpRail(tester);
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('meets the tap-target, label and contrast guidelines', (
    tester,
  ) async {
    await _pumpRail(tester);
    await expectAccessibilityGuidelines(tester);
  });
}
