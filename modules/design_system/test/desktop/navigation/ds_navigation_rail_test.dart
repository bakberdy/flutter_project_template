import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _labels = ['Лента', 'Планы', 'Чаты', 'Профиль'];

List<DsNavigationDestination> _destinations({DsBadge? badge}) => [
  for (final (i, label) in _labels.indexed)
    DsNavigationDestination(
      label: label,
      icon: DsIcons.feedOutline,
      selectedIcon: DsIcons.feedFilled,
      badge: i == 2 ? badge : null,
    ),
];

void main() {
  usePackageAssets();

  Future<void> pumpRail(
    WidgetTester tester, {
    int? selected = 0,
    ValueChanged<int>? onSelected,
    VoidCallback? onMenu,
    String? fabLabel,
    VoidCallback? onFab,
    DsNavigationRailAlignment alignment = DsNavigationRailAlignment.top,
    DsBadge? badge,
    Size size = const Size(1000, 800),
  }) => pumpDesktop(
    tester,
    Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsNavigationRail(
          destinations: _destinations(badge: badge),
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          onMenuPressed: onMenu,
          fabLabel: fabLabel,
          onFabPressed: onFab,
          alignment: alignment,
          semanticLabel: 'Sections',
        ),
        const Expanded(child: SizedBox()),
      ],
    ),
    size: size,
    align: false,
  );

  testWidgets('80 wide on Surface with an Outline Variant end line', (
    tester,
  ) async {
    await pumpRail(tester);
    final rail = find.byType(DsNavigationRail);
    expect(tester.getSize(rail), const Size(80, 800));
    final box = tester.widget<Container>(
      find.descendant(of: rail, matching: find.byType(Container)).first,
    );
    final scheme = DsTheme.light().colorScheme;
    expect(box.color, scheme.surface);
    final foreground = box.foregroundDecoration as BoxDecoration?;
    final border = foreground?.border as BorderDirectional?;
    expect(border?.end.color, scheme.outlineVariant);
    expect(border?.end.width, 1);
    expect(find.byType(DsNavigationItem), findsNWidgets(4));
    // First item 12 below the top without a header.
    final first = tester.getTopLeft(find.byType(DsNavigationItem).first);
    expect(first.dy, 12);
  });

  testWidgets('header with menu and FAB, items 24 below it and 12 apart', (
    tester,
  ) async {
    var menu = 0;
    var created = 0;
    await pumpRail(
      tester,
      onMenu: () => menu++,
      fabLabel: 'Создать встречу',
      onFab: () => created++,
    );
    expect(find.byType(DsIconButton), findsOneWidget);
    expect(find.bySemanticsLabel('Open menu'), findsOneWidget);
    await tester.tap(find.byType(DsIconButton));
    await tester.tap(find.byType(DsFab));
    expect(menu, 1);
    expect(created, 1);
    final fabBottom = tester.getBottomLeft(find.byType(DsFab)).dy;
    final items = find.byType(DsNavigationItem);
    expect(tester.getTopLeft(items.first).dy, fabBottom + 24);
    expect(
      tester.getTopLeft(items.at(1)).dy - tester.getBottomLeft(items.first).dy,
      12,
    );
  });

  testWidgets('Center alignment centres the destinations', (tester) async {
    await pumpRail(tester, alignment: DsNavigationRailAlignment.center);
    final items = find.byType(DsNavigationItem);
    final top = tester.getTopLeft(items.first).dy;
    final bottom = tester.getBottomLeft(items.last).dy;
    // Area from 12 to 800 - 24.
    expect((top - 12 - (776 - bottom)).abs(), lessThan(1));
  });

  testWidgets('tap selects, selected item and badge are announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final taps = <int>[];
    await pumpRail(
      tester,
      onSelected: taps.add,
      badge: const DsBadge.dot(
        size: DsBadgeSize.small,
        tone: DsBadgeTone.error,
        semanticLabel: 'Есть новое',
      ),
    );
    await tester.tap(find.text('Профиль'));
    expect(taps, [3]);
    final items = tester
        .widgetList<DsNavigationItem>(find.byType(DsNavigationItem))
        .toList();
    expect(items.map((item) => item.selected), [true, false, false, false]);
    expect(
      items.every((item) => item.layout == DsNavigationItemLayout.vertical),
      isTrue,
    );
    expect(
      tester.getSemantics(find.text('Чаты')).label,
      'Чаты\nЕсть новое',
    );
    final group = tester.getSemantics(
      find
          .descendant(
            of: find.byType(DsNavigationRail),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(group.role, SemanticsRole.navigation);
    expect(group.label, 'Sections');
    handle.dispose();
  });

  testWidgets('nothing selected and disabled destinations', (tester) async {
    final taps = <int>[];
    await pumpDesktop(
      tester,
      SizedBox(
        height: 600,
        child: DsNavigationRail(
          destinations: const [
            DsNavigationDestination(
              label: 'Лента',
              icon: DsIcons.feedOutline,
              selectedIcon: DsIcons.feedFilled,
            ),
            DsNavigationDestination(
              label: 'Планы',
              icon: DsIcons.plansOutline,
              selectedIcon: DsIcons.plansFilled,
            ),
            DsNavigationDestination(
              label: 'Профиль',
              icon: DsIcons.profileOutline,
              selectedIcon: DsIcons.profileFilled,
              enabled: false,
            ),
          ],
          selectedIndex: null,
          onSelected: taps.add,
        ),
      ),
    );
    final items = tester.widgetList<DsNavigationItem>(
      find.byType(DsNavigationItem),
    );
    expect(items.any((item) => item.selected), isFalse);
    expect(items.last.onPressed, isNull);
    await tester.tap(find.text('Профиль'));
    expect(taps, isEmpty);
  });

  testWidgets('↓ / ↑ move focus between items and stop at the ends', (
    tester,
  ) async {
    await pumpRail(tester);
    final nodes = [
      for (final label in _labels) Focus.of(tester.element(find.text(label))),
    ];
    nodes.first.requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(nodes[1].hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(nodes[3].hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowUp);
    expect(nodes[2].hasFocus, isTrue);
  });

  testWidgets('default accessible name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      SizedBox(
        height: 600,
        child: DsNavigationRail(
          destinations: _destinations(),
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    final group = tester.getSemantics(
      find
          .descendant(
            of: find.byType(DsNavigationRail),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(group.label, 'Navigation');
    handle.dispose();
  });

  testWidgets('short height scrolls; unbounded height hugs', (tester) async {
    await pumpRail(
      tester,
      onMenu: () {},
      fabLabel: 'Создать',
      onFab: () {},
      size: const Size(800, 240),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    // The whole rail scrolls: the header moves with the items.
    final menuTop = tester.getTopLeft(find.byType(DsIconButton)).dy;
    await tester.drag(find.byType(DsNavigationRail), const Offset(0, -100));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byType(DsIconButton)).dy,
      lessThan(menuTop),
    );

    await pumpDesktop(
      tester,
      SingleChildScrollView(
        child: DsNavigationRail(
          destinations: _destinations(),
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DsNavigationRail)).height,
      lessThan(400),
    );
  });
}
