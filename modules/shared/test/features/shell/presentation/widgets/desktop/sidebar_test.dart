import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

const _sections = [
  ('Очередь', DsIcons.warning),
  ('Пользователи', DsIcons.person),
  ('Встречи', DsIcons.plansOutline),
  ('Места', DsIcons.mapPin),
  ('Метрики', DsIcons.chart),
  ('Инциденты', DsIcons.error),
];

List<DsNavigationDestination> _destinations() => [
  for (final (i, (label, icon)) in _sections.indexed)
    DsNavigationDestination(
      label: label,
      icon: icon,
      selectedIcon: icon,
      badge: i == 0 ? const DsBadge.count(3) : null,
    ),
];

void main() {
  usePackageAssets();

  final sidebar = find.byType(Sidebar);
  final items = find.byType(DsNavigationItem);
  final theme = DsTheme.light();

  Future<void> pumpSidebar(
    WidgetTester tester, {
    bool? collapsed,
    ValueChanged<bool>? onCollapsedChanged,
    ValueChanged<int>? onSelected,
    int? selected = 0,
    bool footer = true,
    Size size = const Size(1440, 900),
  }) => pumpShell(
    tester,
    size: size,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Sidebar(
          destinations: _destinations(),
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          brand: 'Example Admin',
          sectionLabel: 'Разделы',
          collapsed: collapsed,
          onCollapsedChanged: onCollapsedChanged,
          semanticLabel: 'Разделы админки',
          footerBuilder: footer
              ? (context, compact) => DsNavigationItem(
                  label: 'Модерация',
                  icon: DsIcons.settings,
                  selectedIcon: DsIcons.settings,
                  selected: false,
                  showLabel: !compact,
                  onPressed: () {},
                )
              : null,
        ),
        const Expanded(child: SizedBox()),
      ],
    ),
  );

  testWidgets('expanded at 1440: 264 wide, brand, label, items, footer', (
    tester,
  ) async {
    await pumpSidebar(tester);
    expect(tester.getSize(sidebar), const Size(264, 900));
    final container = tester.widget<Container>(
      find.descendant(of: sidebar, matching: find.byType(Container)).first,
    );
    expect(container.color, theme.colorScheme.surfaceContainerLow);
    final foreground = container.foregroundDecoration as BoxDecoration?;
    final border = foreground?.border as BorderDirectional?;
    expect(border?.end.color, theme.colorScheme.outlineVariant);
    final brand = tester.widget<Text>(find.text('Example Admin'));
    expect(brand.style?.color, theme.colorScheme.primary);
    expect(tester.getTopLeft(find.text('Example Admin')).dx, 16);
    final label = tester.widget<Text>(find.text('Разделы'));
    expect(label.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(items, findsNWidgets(7));
    expect(tester.getSize(items.first).width, 232);
    expect(
      tester.getTopLeft(items.at(1)).dy - tester.getBottomLeft(items.first).dy,
      4,
    );
    final selected = tester.widgetList<DsNavigationItem>(items).first;
    expect(selected.selected, isTrue);
    expect(selected.showLabel, isTrue);
    expect(find.byType(DsDivider), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Модерация')).dy,
      greaterThan(tester.getBottomLeft(find.byType(DsDivider)).dy),
    );
    // No toggle without a listener.
    expect(find.byType(DsIconButton), findsNothing);
  });

  testWidgets('automatic: compact below 1200, 88 wide icon-only items', (
    tester,
  ) async {
    await pumpSidebar(tester, size: const Size(1000, 800));
    expect(tester.getSize(sidebar).width, 88);
    expect(find.text('Example Admin'), findsNothing);
    expect(find.text('Разделы'), findsNothing);
    expect(find.text('Пользователи'), findsNothing);
    expect(
      tester.widgetList<DsNavigationItem>(items).every((i) => !i.showLabel),
      isTrue,
    );
    expect(tester.getSize(items.first), const Size(64, 48));
    expect(find.byType(DsTooltip), findsNWidgets(7));
  });

  testWidgets('controlled: collapsed true at 1440, false at 1000', (
    tester,
  ) async {
    await pumpSidebar(tester, collapsed: true);
    expect(tester.getSize(sidebar).width, 88);
    await pumpSidebar(tester, collapsed: false, size: const Size(1000, 800));
    expect(tester.getSize(sidebar).width, 264);
  });

  testWidgets('toggle reports the new layout with its own name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final changes = <bool>[];
    await pumpSidebar(
      tester,
      collapsed: false,
      onCollapsedChanged: changes.add,
    );
    expect(find.bySemanticsLabel('Collapse menu'), findsOneWidget);
    expect(
      tester.widget<DsIconButton>(find.byType(DsIconButton)).icon,
      DsIcons.arrowBack,
    );
    await tester.tap(find.byType(DsIconButton));
    await pumpSidebar(tester, collapsed: true, onCollapsedChanged: changes.add);
    expect(find.bySemanticsLabel('Expand menu'), findsOneWidget);
    await tester.tap(find.byType(DsIconButton));
    expect(changes, [true, false]);
    handle.dispose();
  });

  testWidgets('tap selects; compact items keep their names', (tester) async {
    final handle = tester.ensureSemantics();
    final taps = <int>[];
    await pumpSidebar(tester, onSelected: taps.add, collapsed: true);
    await tester.tap(items.at(1));
    expect(taps, [1]);
    expect(find.bySemanticsLabel('Пользователи'), findsOneWidget);
    final group = tester.getSemantics(
      find.descendant(of: sidebar, matching: find.byType(Semantics)).first,
    );
    expect(group.role, SemanticsRole.navigation);
    expect(group.label, 'Разделы админки');
    handle.dispose();
  });

  testWidgets('landmark false is not a navigation node of its own', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpShell(
      tester,
      size: const Size(1440, 900),
      child: Row(
        children: [
          Sidebar(
            destinations: _destinations(),
            selectedIndex: 0,
            onSelected: (_) {},
            landmark: false,
            semanticLabel: 'Разделы админки',
          ),
        ],
      ),
    );

    expect(find.bySemanticsLabel('Разделы админки'), findsNothing);
    expect(find.bySemanticsLabel('Пользователи'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('↓ / ↑ move focus between destinations', (tester) async {
    await pumpSidebar(tester);
    FocusNode node(String label) => Focus.of(tester.element(find.text(label)));
    node('Очередь').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowDown);
    expect(node('Пользователи').hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowUp);
    await pressKey(tester, LogicalKeyboardKey.arrowUp);
    expect(node('Очередь').hasFocus, isTrue);
  });

  testWidgets('short height: destinations scroll, no overflow', (tester) async {
    await pumpSidebar(
      tester,
      size: const Size(1440, 300),
      onCollapsedChanged: (_) {},
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    // The whole column scrolls: header, items and footer move together.
    final brandTop = tester.getTopLeft(find.text('Example Admin')).dy;
    await tester.drag(sidebar, const Offset(0, -200));
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Example Admin')).dy,
      lessThan(brandTop),
    );
    expect(find.text('Модерация').hitTestable(), findsOneWidget);
  });

  testWidgets('tall window: footer at the bottom; default name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpShell(
      tester,
      size: const Size(1440, 900),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(
            destinations: _destinations(),
            selectedIndex: 0,
            onSelected: (_) {},
            footerBuilder: (context, compact) => const SizedBox(height: 48),
          ),
        ],
      ),
    );
    final divider = tester.getRect(find.byType(DsDivider));
    expect(divider.top, closeTo(900 - 12 - 48 - 8 - divider.height, 0.5));
    final group = tester.getSemantics(
      find.descendant(of: sidebar, matching: find.byType(Semantics)).first,
    );
    expect(group.label, 'Main navigation');
    handle.dispose();
  });
}
