import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/navigation/internal/ds_step_marker.dart';
import 'package:design_system/src/common/navigation/internal/ds_tab_item.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).last).dsColors;

/// Rects (in global coordinates, relative to the stepper) and colors of
/// the 2 dp connectors of the only stepper.
List<(Rect, Color)> stepConnectors(WidgetTester tester) {
  final stepper = tester.getRect(find.byType(DsStepper));
  return [
    for (final element
        in find
            .descendant(
              of: find.byType(DsStepper),
              matching: find.byType(ColoredBox),
            )
            .evaluate())
      if (tester.getSize(find.byWidget(element.widget)).shortestSide == 2)
        (
          tester.getRect(find.byWidget(element.widget)).shift(-stepper.topLeft),
          (element.widget as ColoredBox).color,
        ),
  ];
}

Widget _rtl(Widget child) =>
    Directionality(textDirection: TextDirection.rtl, child: _stretched(child));

const _tabs = [
  DsTab(label: 'Описание'),
  DsTab(label: 'Участники', icon: DsIcons.person),
  DsTab(label: 'Чат'),
];

class _TabsHost extends StatefulWidget {
  const _TabsHost({
    this.tabs = _tabs,
    this.initial = 0,
    this.layout = DsTabsLayout.fixed,
    this.appearance = DsTabsAppearance.primary,
  });

  final List<DsTab> tabs;
  final int initial;
  final DsTabsLayout layout;
  final DsTabsAppearance appearance;

  @override
  State<_TabsHost> createState() => _TabsHostState();
}

class _TabsHostState extends State<_TabsHost> {
  late int selected = widget.initial;
  final List<int> calls = [];

  /// Changes the selection from outside, as a parent rebuild would.
  void select(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => DsTabs(
    tabs: widget.tabs,
    selectedIndex: selected,
    layout: widget.layout,
    appearance: widget.appearance,
    semanticLabel: 'Разделы',
    onChanged: (index) => setState(() {
      calls.add(index);
      selected = index;
    }),
  );
}

void main() {
  group('DsTabs', () {
    for (final appearance in DsTabsAppearance.values) {
      testWidgets('fixed ${appearance.name}: equal shares, 48 high', (
        tester,
      ) async {
        await pumpAction(
          tester,
          _TabsHost(appearance: appearance),
          width: 390,
          layout: _stretched,
        );
        final widths = [
          for (final element in find.byType(DsTabItem).evaluate())
            tester.getSize(find.byWidget(element.widget)).width,
        ];
        expect(widths.toSet(), hasLength(1));
        expect(tester.getSize(find.byType(DsTabs)).height, 48);
        final selected = frameOf(
          tester,
          find.widgetWithText(DsTabItem, 'Описание'),
        );
        final scheme = _scheme(tester);
        if (appearance == DsTabsAppearance.filled) {
          expect(selected.style.background, scheme.primary);
          expect(selected.style.content, scheme.onPrimary);
        } else {
          expect(selected.style.background, isNull);
          expect(selected.style.content, scheme.primary);
          // The 2 dp bottom indicator.
          final indicator = tester.widget<ColoredBox>(
            find.descendant(
              of: find.widgetWithText(DsTabItem, 'Описание'),
              matching: find.byType(ColoredBox),
            ),
          );
          expect(indicator.color, scheme.primary);
        }
        expect(
          frameOf(
            tester,
            find.widgetWithText(DsTabItem, 'Чат'),
          ).style.content,
          scheme.onSurfaceVariant,
        );
      });
    }

    testWidgets('scrollable: tabs hug, the selected tab is revealed', (
      tester,
    ) async {
      const long = [
        DsTab(label: 'Описание встречи'),
        DsTab(label: 'Участники встречи'),
        DsTab(label: 'Обсуждение в чате'),
        DsTab(label: 'Фотографии места'),
        DsTab(label: 'Правила и условия'),
      ];
      await pumpAction(
        tester,
        const _TabsHost(
          tabs: long,
          initial: 4,
          layout: DsTabsLayout.scrollable,
        ),
        width: 320,
        layout: _stretched,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final last = tester.getRect(find.text('Правила и условия'));
      expect(last.right, lessThanOrEqualTo(320));
      expect(last.left, greaterThanOrEqualTo(0));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('tap selects; a repeated tap does nothing; disabled ignored', (
      tester,
    ) async {
      const tabs = [
        DsTab(label: 'Описание'),
        DsTab(label: 'Участники'),
        DsTab(label: 'Чат', enabled: false),
      ];
      await pumpAction(
        tester,
        const _TabsHost(tabs: tabs),
        layout: _stretched,
      );
      await tester.tap(find.text('Участники'));
      await tester.pump();
      await tester.tap(find.text('Участники'));
      await tester.tap(find.text('Чат'), warnIfMissed: false);
      await tester.pump();
      final state = tester.state<_TabsHostState>(find.byType(_TabsHost));
      expect(state.calls, [1]);
    });

    Future<List<int>> keys(
      WidgetTester tester,
      List<LogicalKeyboardKey> pressed, {
      bool rtl = false,
      List<DsTab> tabs = _tabs,
    }) async {
      await pumpAction(
        tester,
        _TabsHost(tabs: tabs),
        layout: rtl ? _rtl : _stretched,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final key in pressed) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      return tester.state<_TabsHostState>(find.byType(_TabsHost)).calls;
    }

    testWidgets('arrows, Home and End move focus and selection', (
      tester,
    ) async {
      final calls = await keys(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]);
      expect(calls, [1, 2, 1, 0, 2]);
    });

    testWidgets('arrows skip disabled tabs', (tester) async {
      final calls = await keys(
        tester,
        [LogicalKeyboardKey.arrowRight],
        tabs: const [
          DsTab(label: 'Описание'),
          DsTab(label: 'Участники', enabled: false),
          DsTab(label: 'Чат'),
        ],
      );
      expect(calls, [2]);
    });

    testWidgets('arrows are mirrored in RTL', (tester) async {
      final calls = await keys(tester, [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ], rtl: true);
      expect(calls, [1, 0]);
    });

    testWidgets('keyboard focus shows the ring', (tester) async {
      await keys(tester, const []);
      final selected = find.widgetWithText(DsTabItem, 'Описание');
      final ring = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: selected, matching: find.byType(DecoratedBox)),
          )
          .where((box) => box.position == DecorationPosition.foreground)
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>();
      expect(ring.single.shape, isA<OutlinedBorder>());
    });

    testWidgets('icon before and badge after the label', (tester) async {
      await pumpAction(
        tester,
        DsTabs(
          tabs: const [
            DsTab(label: 'Описание'),
            DsTab(
              label: 'Заявки',
              icon: DsIcons.person,
              badge: DsBadge.dot(
                size: DsBadgeSize.small,
                tone: DsBadgeTone.error,
                semanticLabel: 'новые заявки',
              ),
            ),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        layout: _stretched,
      );
      final icon = tester.getRect(find.byType(DsIcon));
      final label = tester.getRect(find.text('Заявки'));
      final badge = tester.getRect(find.byType(DsBadge));
      expect(icon.right, lessThan(label.left));
      expect(badge.left, greaterThan(label.right));
      expect(badge.width, 6);
    });

    testWidgets('semantics: tab bar of selectable tabs', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsTabs(
          tabs: const [
            DsTab(label: 'Описание'),
            DsTab(label: 'Участники'),
            DsTab(label: 'Чат', enabled: false),
          ],
          selectedIndex: 0,
          semanticLabel: 'Разделы',
          onChanged: (_) {},
        ),
        layout: _stretched,
      );
      final bar = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.tabBar,
      );
      expect(
        tester.getSemantics(bar),
        isSemantics(label: 'Разделы'),
      );
      expect(
        tester.getSemantics(bar).getSemanticsData().role,
        SemanticsRole.tabBar,
      );
      final first = tester.getSemantics(
        find.ancestor(
          of: find.text('Описание'),
          matching: find.byType(InkWell),
        ),
      );
      expect(first.getSemanticsData().role, SemanticsRole.tab);
      expect(
        first,
        isSemantics(
          label: 'Описание',
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.ancestor(of: find.text('Чат'), matching: find.byType(InkWell)),
        ),
        isSemantics(
          label: 'Чат',
          isSelected: false,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('no overflow at 320 with 5 tabs and text scale 2', (
      tester,
    ) async {
      for (final layout in DsTabsLayout.values) {
        await pumpAction(
          tester,
          _TabsHost(
            layout: layout,
            tabs: const [
              DsTab(label: 'Описание', icon: DsIcons.info),
              DsTab(label: 'Участники'),
              DsTab(label: 'Чат'),
              DsTab(label: 'Фото'),
              DsTab(label: 'Правила'),
            ],
          ),
          width: 320,
          textScale: 2,
          layout: _stretched,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: layout.name);
      }
    });

    testWidgets('unbounded width falls back to the Figma width', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const _TabsHost(),
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.getSize(find.byType(DsTabs)).width, 390);
    });
  });

  group('DsNavigationItem', () {
    Future<List<String>> pumpItem(
      WidgetTester tester, {
      required DsNavigationItemLayout layout,
      bool selected = false,
      bool enabled = true,
      DsBadge? badge,
    }) async {
      final taps = <String>[];
      await pumpAction(
        tester,
        DsNavigationItem(
          label: 'Лента',
          icon: DsIcons.feedOutline,
          selectedIcon: DsIcons.feedFilled,
          selected: selected,
          layout: layout,
          badge: badge,
          onPressed: enabled ? () => taps.add('tap') : null,
        ),
        width: 232,
        layout: _stretched,
      );
      return taps;
    }

    DsIcons shownIcon(WidgetTester tester) =>
        tester.widget<DsIcon>(find.byType(DsIcon)).icon;

    testWidgets('horizontal selected: Secondary Container, filled icon', (
      tester,
    ) async {
      final taps = await pumpItem(
        tester,
        layout: DsNavigationItemLayout.horizontal,
        selected: true,
        badge: const DsBadge.count(3),
      );
      final scheme = _scheme(tester);
      final style = frameOf(tester).style;
      expect(style.background, scheme.secondaryContainer);
      expect(style.content, scheme.onSecondaryContainer);
      expect(style.stateLayer, scheme.primary);
      expect(shownIcon(tester), DsIcons.feedFilled);
      expect(tester.getSize(find.byType(DsNavigationItem)).height, 48);
      final badge = tester.getRect(find.byType(DsBadge));
      expect(232 - badge.right, 12);
      await tester.tap(find.text('Лента'));
      expect(taps, ['tap']);
    });

    testWidgets('horizontal unselected and disabled', (tester) async {
      final taps = await pumpItem(
        tester,
        layout: DsNavigationItemLayout.horizontal,
        enabled: false,
      );
      final scheme = _scheme(tester);
      final style = frameOf(tester).style;
      expect(style.background, isNull);
      expect(
        style.content,
        scheme.onSurfaceVariant.withValues(alpha: DsState.disabledContent),
      );
      expect(shownIcon(tester), DsIcons.feedOutline);
      await tester.tap(find.text('Лента'), warnIfMissed: false);
      expect(taps, isEmpty);
    });

    testWidgets('vertical: indicator, label below, dot badge on the icon', (
      tester,
    ) async {
      final taps = await pumpItem(
        tester,
        layout: DsNavigationItemLayout.vertical,
        selected: true,
        badge: const DsBadge.dot(
          size: DsBadgeSize.small,
          tone: DsBadgeTone.error,
        ),
      );
      expect(shownIcon(tester), DsIcons.feedFilled);
      final scheme = _scheme(tester);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).color,
        scheme.onSecondaryContainer,
      );
      final icon = tester.getRect(find.byType(DsIcon));
      final label = tester.getRect(find.text('Лента'));
      expect(label.top, greaterThan(icon.bottom));
      final badge = tester.getRect(find.byType(DsBadge));
      expect(badge.size, const Size.square(6));
      // (34, 4) inside the 56 × 32 indicator around the icon.
      expect(badge.left - (icon.left - 16), 34);
      expect(badge.top - (icon.top - 4), 4);
      await tester.tap(find.text('Лента'));
      expect(taps, ['tap']);
    });

    testWidgets('vertical: Enter activates, keyboard focus rings', (
      tester,
    ) async {
      final taps = await pumpItem(
        tester,
        layout: DsNavigationItemLayout.vertical,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final rings = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .where(
            (decoration) =>
                decoration.shape is StadiumBorder &&
                (decoration.shape as StadiumBorder).side != BorderSide.none,
          );
      expect(rings, hasLength(1));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, ['tap']);
    });

    testWidgets('vertical disabled: no taps, 38 %', (tester) async {
      final taps = await pumpItem(
        tester,
        layout: DsNavigationItemLayout.vertical,
        enabled: false,
      );
      await tester.tap(find.text('Лента'), warnIfMissed: false);
      expect(taps, isEmpty);
      final scheme = _scheme(tester);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).color,
        scheme.onSurfaceVariant.withValues(alpha: DsState.disabledContent),
      );
    });

    testWidgets('semantics: selected button with the badge meaning', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final layout in DsNavigationItemLayout.values) {
        await pumpItem(
          tester,
          layout: layout,
          selected: true,
          badge: const DsBadge.dot(semanticLabel: 'новое'),
        );
        expect(
          tester.getSemantics(find.text('Лента')),
          isSemantics(
            label: 'Лента\nновое',
            isButton: true,
            isSelected: true,
            isEnabled: true,
            hasTapAction: true,
            isFocusable: true,
          ),
          reason: layout.name,
        );
      }
      handle.dispose();
    });
  });

  group('DsBreadcrumbs', () {
    testWidgets('full: links call back, current is plain text', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [
            DsBreadcrumb(label: 'Главная', onPressed: () => taps.add('1')),
            DsBreadcrumb(label: 'Встречи', onPressed: () => taps.add('2')),
          ],
          current: 'Походы',
        ),
        layout: _stretched,
      );
      expect(find.byType(DsLink), findsNWidgets(2));
      expect(find.byType(DsIcon), findsNWidgets(2));
      await tester.tap(find.text('Встречи'));
      await tester.tap(find.text('Главная'));
      expect(taps, ['2', '1']);
      expect(
        find.ancestor(
          of: find.text('Походы'),
          matching: find.byType(DsLink),
        ),
        findsNothing,
      );
    });

    testWidgets('collapsed: "…", parent link, current', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [
            DsBreadcrumb(label: 'Главная', onPressed: () {}),
            DsBreadcrumb(label: 'Встречи', onPressed: () {}),
          ],
          current: 'Походы',
          layout: DsBreadcrumbsLayout.collapsed,
        ),
        layout: _stretched,
      );
      expect(find.text('…'), findsOneWidget);
      expect(find.text('Главная'), findsNothing);
      expect(find.byType(DsLink), findsOneWidget);
      expect(find.bySemanticsLabel('Breadcrumbs'), findsOneWidget);
      expect(find.bySemanticsLabel('1 more'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('long paths wrap; separators point left in RTL', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [
            for (final label in ['Главная', 'Встречи', 'Алматы', 'Горы'])
              DsBreadcrumb(label: label, onPressed: () {}),
          ],
          current: 'Поход на Кок-Жайляу в субботу',
        ),
        width: 320,
        textScale: 2,
        layout: _rtl,
      );
      expect(tester.takeException(), isNull);
      final flip = tester.widget<Transform>(
        find
            .ancestor(
              of: find.byType(DsIcon).first,
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(flip.transform.entry(0, 0), -1);
      final first = tester.getRect(find.text('Главная'));
      final current = tester.getRect(
        find.text('Поход на Кок-Жайляу в субботу'),
      );
      expect(current.top, greaterThan(first.top));
    });
  });

  group('DsStepper', () {
    const steps = [
      DsStep(title: 'Данные'),
      DsStep(title: 'Проверка'),
      DsStep(title: 'Готово'),
    ];

    List<DsStepStatus> statuses(WidgetTester tester) => [
      for (final marker in tester.widgetList<DsStepMarker>(
        find.byType(DsStepMarker),
      ))
        marker.status,
    ];

    testWidgets('horizontal: done, current, upcoming with connectors', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsStepper(steps: steps, currentIndex: 1),
        width: 560,
        locale: const Locale('ru'),
        layout: _stretched,
      );
      expect(statuses(tester), [
        DsStepStatus.done,
        DsStepStatus.current,
        DsStepStatus.upcoming,
      ]);
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).icon,
        DsIcons.check,
      );
      expect(find.text('Завершено'), findsOneWidget);
      expect(find.text('Текущий шаг'), findsOneWidget);
      expect(find.text('Следующий шаг'), findsOneWidget);
      final markers = find.byType(DsStepMarker);
      expect(tester.getSize(markers.first), const Size.square(32));
      // Equal shares with a 16 gap: (560 - 32) / 3 = 176.
      expect(tester.getTopLeft(markers.at(1)).dx, 192);
      final scheme = _scheme(tester);
      // Connectors run from 8 after a marker to 8 before the next one.
      expect(stepConnectors(tester), [
        (const Rect.fromLTWH(40, 15, 144, 2), scheme.primary),
        (const Rect.fromLTWH(232, 15, 144, 2), scheme.outlineVariant),
      ]);
    });

    testWidgets('error on the current step; caller text wins', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsStepper(steps: steps, currentIndex: 1, hasError: true),
        locale: const Locale('ru'),
        layout: _stretched,
      );
      expect(statuses(tester)[1], DsStepStatus.error);
      final scheme = _scheme(tester);
      expect(
        tester.widget<Text>(find.text('Нужно исправить')).style?.color,
        scheme.error,
      );
      await pumpAction(
        tester,
        DsStepper(
          steps: steps,
          currentIndex: 1,
          hasError: true,
          errorText: 'Добавьте фото',
        ),
        layout: _stretched,
      );
      expect(find.text('Добавьте фото'), findsOneWidget);
    });

    testWidgets('vertical: column with connectors between markers', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsStepper(
          steps: const [
            ...steps,
            DsStep(title: 'Шаг 4'),
            DsStep(title: 'Шаг 5'),
          ],
          currentIndex: 0,
          orientation: DsStepperOrientation.vertical,
        ),
        width: 560,
        layout: _stretched,
      );
      final markers = find.byType(DsStepMarker);
      expect(markers, findsNWidgets(5));
      final first = tester.getRect(markers.at(0));
      final second = tester.getRect(markers.at(1));
      expect(first.left, second.left);
      // Step 40 high (texts) + gap 24.
      expect(second.top - first.top, 64);
      expect(statuses(tester).first, DsStepStatus.current);
    });

    testWidgets('semantics: step position, title and status', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsStepper(steps: steps, currentIndex: 1),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.text('Проверка')),
        isSemantics(label: 'Проверка\nStep 2 of 3\nCurrent step'),
      );
      handle.dispose();
    });

    testWidgets('no overflow at 320, text scale 2, unbounded width', (
      tester,
    ) async {
      for (final orientation in DsStepperOrientation.values) {
        await pumpAction(
          tester,
          DsStepper(
            steps: const [
              ...steps,
              DsStep(title: 'Подтверждение участия'),
              DsStep(title: 'Шаг 5'),
            ],
            currentIndex: 2,
            orientation: orientation,
          ),
          width: 320,
          textScale: 2,
          // A page scrolls when five wrapped steps outgrow the screen.
          layout: (child) => SingleChildScrollView(child: _stretched(child)),
        );
        expect(tester.takeException(), isNull, reason: orientation.name);
      }
      await pumpAction(
        tester,
        DsStepper(steps: steps, currentIndex: 0),
        width: 840,
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.getSize(find.byType(DsStepper)).width, 560);
    });
  });

  group('DsStepIndicator', () {
    testWidgets('text and segments up to the current step', (tester) async {
      await pumpAction(
        tester,
        const DsStepIndicator(count: 3, currentIndex: 1),
        width: 358,
        locale: const Locale('ru'),
        layout: _stretched,
      );
      expect(find.text('Шаг 2 из 3'), findsOneWidget);
      final scheme = _scheme(tester);
      final colors = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(DsStepIndicator),
            matching: find.byType(DecoratedBox),
          ),
        ))
          (box.decoration as BoxDecoration).color,
      ];
      expect(colors, [
        scheme.primary,
        scheme.primary,
        scheme.surfaceContainerHigh,
      ]);
      expect(
        tester.getSize(find.byType(DsStepIndicator)),
        const Size(358, 32),
      );
    });

    testWidgets('no overflow at 320 with text scale 2', (tester) async {
      await pumpAction(
        tester,
        const DsStepIndicator(count: 5, currentIndex: 4),
        width: 320,
        textScale: 2,
        locale: const Locale('kk'),
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('DsTabs (review)', () {
    const long = [
      DsTab(label: 'Описание встречи'),
      DsTab(label: 'Участники встречи'),
      DsTab(label: 'Обсуждение в чате'),
      DsTab(label: 'Фотографии места'),
      DsTab(label: 'Правила и условия'),
    ];

    testWidgets('revealing a tab never scrolls the enclosing page', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await pumpAction(
        tester,
        ListView(
          controller: page,
          children: const [
            SizedBox(height: 600),
            _TabsHost(tabs: long, layout: DsTabsLayout.scrollable),
            SizedBox(height: 1200),
          ],
        ),
        width: 320,
        layout: (child) => child,
      );
      page.jumpTo(300);
      await tester.pumpAndSettle();
      final before = tester.getRect(find.text('Участники встречи'));
      expect(before.right, greaterThan(320));
      await tester.tapAt(Offset(before.left + 8, before.center.dy));
      await tester.pumpAndSettle();
      expect(
        tester.state<_TabsHostState>(find.byType(_TabsHost)).calls,
        [1],
      );
      expect(page.offset, 300);
      final third = tester.getRect(find.text('Участники встречи'));
      expect(third.left, greaterThanOrEqualTo(0));
      expect(third.right, lessThanOrEqualTo(320));
    });

    testWidgets('a selection change re-reveals the selected tab', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const _TabsHost(tabs: long, layout: DsTabsLayout.scrollable),
        width: 320,
        layout: _stretched,
      );
      await tester.pumpAndSettle();
      tester.state<_TabsHostState>(find.byType(_TabsHost)).select(4);
      await tester.pumpAndSettle();
      final last = tester.getRect(find.text('Правила и условия'));
      expect(last.left, greaterThanOrEqualTo(0));
      expect(last.right, lessThanOrEqualTo(320));
    });

    for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
      testWidgets(
        'disabled selected tab: Tab reaches the first enabled tab; '
        '${key.keyLabel} selects it',
        (tester) async {
          await pumpAction(
            tester,
            const _TabsHost(
              tabs: [
                DsTab(label: 'Описание', enabled: false),
                DsTab(label: 'Участники'),
                DsTab(label: 'Чат'),
              ],
            ),
            layout: _stretched,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            Focus.of(tester.element(find.text('Участники'))).hasPrimaryFocus,
            isTrue,
          );
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          expect(
            tester.state<_TabsHostState>(find.byType(_TabsHost)).calls,
            [1],
          );
        },
      );
    }

    testWidgets('one Tab stop: the selected tab, then out of the bar', (
      tester,
    ) async {
      await pumpAction(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TabsHost(initial: 2),
            DsLink(label: 'Дальше', onPressed: () {}),
          ],
        ),
        layout: (child) => child,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Чат'))).hasPrimaryFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(Focus.of(tester.element(find.text('Чат'))).hasFocus, isFalse);
      expect(
        Focus.of(tester.element(find.text('Дальше'))).hasPrimaryFocus,
        isTrue,
      );
    });

    testWidgets('fixed, 5 tabs with icons and badges at 320: no overflow', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsTabs(
          tabs: [
            for (final label in ['Описание', 'Участники', 'Чат', 'Фото', 'Ещё'])
              DsTab(
                label: label,
                icon: DsIcons.feedOutline,
                badge: const DsBadge.count(120),
              ),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        width: 320,
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
      // No room for a 48 label beside the icon: the icons are dropped.
      expect(find.byType(DsIcon), findsNothing);
    });

    testWidgets('the badge meaning joins the tab label; no button flag', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsTabs(
          tabs: const [
            DsTab(label: 'Описание'),
            DsTab(label: 'Заявки', badge: DsBadge.count(3)),
            DsTab(
              label: 'Чат',
              badge: DsBadge.dot(semanticLabel: 'новые'),
            ),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.text('Заявки')),
        isSemantics(label: 'Заявки\n3', isButton: false, isSelected: false),
      );
      expect(
        tester.getSemantics(find.text('Чат')),
        isSemantics(label: 'Чат\nновые', isButton: false),
      );
      expect(
        tester.getSemantics(find.text('Описание')),
        isSemantics(label: 'Описание', isButton: false, isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('fixed with enlarged text: labels that no longer fit make '
        'the row scroll instead of cutting them', (tester) async {
      Future<void> pumpTabs(double textScale) => pumpAction(
        tester,
        const _TabsHost(),
        width: 390,
        layout: (child) => Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: _stretched(child),
          ),
        ),
      );
      final scrollView = find.descendant(
        of: find.byType(DsTabs),
        matching: find.byType(SingleChildScrollView),
      );

      await pumpTabs(1);
      expect(scrollView, findsNothing);

      await pumpTabs(2.35);
      expect(tester.takeException(), isNull);
      expect(scrollView, findsOneWidget);
      for (final element in find.byType(DsTabItem).evaluate()) {
        final label = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byWidget(element.widget),
            matching: find.byType(RichText),
          ),
        );
        expect(label.didExceedMaxLines, isFalse);
        expect(
          label.size.width,
          greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
        );
      }
    });

    testWidgets('the tab list can grow and shrink', (tester) async {
      Future<void> pumpTabs(int count) => pumpAction(
        tester,
        _TabsHost(
          tabs: [
            for (var i = 0; i < count; i++) DsTab(label: 'Раздел ${i + 1}'),
          ],
        ),
        layout: _stretched,
      );
      await pumpTabs(3);
      await pumpTabs(5);
      expect(find.byType(DsTabItem), findsNWidgets(5));
      await pumpTabs(2);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(DsTabItem), findsNWidgets(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(
        tester.state<_TabsHostState>(find.byType(_TabsHost)).calls,
        [1],
      );
    });
  });

  group('DsNavigationItem (review)', () {
    Widget item({
      DsNavigationItemLayout layout = DsNavigationItemLayout.vertical,
      bool selected = false,
      bool enabled = true,
    }) => DsNavigationItem(
      label: 'Лента',
      icon: DsIcons.feedOutline,
      selectedIcon: DsIcons.feedFilled,
      selected: selected,
      layout: layout,
      onPressed: enabled ? () {} : null,
    );

    testWidgets('horizontal: keyboard focus ring; unbounded width 232', (
      tester,
    ) async {
      await pumpAction(
        tester,
        item(layout: DsNavigationItemLayout.horizontal),
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsNavigationItem)).width, 232);
      expect(focusRingOf(tester), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusRingOf(tester), isNotNull);
    });

    testWidgets('vertical: selected label On Surface; disabled at 38 %', (
      tester,
    ) async {
      await pumpAction(tester, item(selected: true), layout: _stretched);
      final scheme = _scheme(tester);
      Color? labelColor() =>
          tester.widget<Text>(find.text('Лента')).style?.color;
      expect(labelColor(), scheme.onSurface);
      await pumpAction(
        tester,
        item(selected: true, enabled: false),
        layout: _stretched,
      );
      expect(
        labelColor(),
        scheme.onSurface.withValues(alpha: DsState.disabledContent),
      );
      expect(
        tester.widget<DsIcon>(find.byType(DsIcon)).color,
        scheme.onSecondaryContainer.withValues(
          alpha: DsState.disabledContent,
        ),
      );
    });

    testWidgets('vertical: the ring comes back after re-enabling', (
      tester,
    ) async {
      bool ringShown() => tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .any(
            (decoration) =>
                decoration.shape is StadiumBorder &&
                (decoration.shape as StadiumBorder).side != BorderSide.none,
          );
      await pumpAction(tester, item(), layout: _stretched);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShown(), isTrue);
      await pumpAction(tester, item(enabled: false), layout: _stretched);
      expect(ringShown(), isFalse);
      await pumpAction(tester, item(), layout: _stretched);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringShown(), isTrue);
    });
  });

  group('DsBreadcrumbs (review)', () {
    testWidgets('no line ends with a separator; unbounded width', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [
            for (final label in ['Главная', 'Встречи', 'Алматы', 'Горы'])
              DsBreadcrumb(label: label, onPressed: () {}),
          ],
          current: 'Поход на Кок-Жайляу',
        ),
        width: 200,
        layout: _stretched,
      );
      final texts = [
        for (final element in find.byType(Text).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ];
      for (final element in find.byType(DsIcon).evaluate()) {
        final icon = tester.getRect(find.byWidget(element.widget));
        expect(
          texts.any(
            (text) =>
                text.left > icon.right &&
                (text.center.dy - icon.center.dy).abs() < 12,
          ),
          isTrue,
          reason: 'separator at $icon has a part after it on its line',
        );
      }
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [DsBreadcrumb(label: 'Главная', onPressed: () {})],
          current: 'Походы',
        ),
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.takeException(), isNull);
      // Hugs its path, at most the Figma 560.
      expect(
        tester.getSize(find.byType(DsBreadcrumbs)).width,
        lessThanOrEqualTo(560),
      );
    });

    testWidgets('collapsed with one earlier page shows the full path', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsBreadcrumbs(
          items: [DsBreadcrumb(label: 'Встречи', onPressed: () {})],
          current: 'Походы',
          layout: DsBreadcrumbsLayout.collapsed,
        ),
        layout: _stretched,
      );
      expect(find.text('…'), findsNothing);
      expect(find.text('Встречи'), findsOneWidget);
    });
  });

  group('DsStepper (review)', () {
    const four = [
      DsStep(title: 'Данные'),
      DsStep(title: 'Фото'),
      DsStep(title: 'Проверка'),
      DsStep(title: 'Готово'),
    ];

    testWidgets('connectors are mirrored in RTL', (tester) async {
      await pumpAction(
        tester,
        DsStepper(
          steps: const [
            DsStep(title: 'Данные'),
            DsStep(title: 'Проверка'),
            DsStep(title: 'Готово'),
          ],
          currentIndex: 1,
        ),
        width: 560,
        layout: _rtl,
      );
      final scheme = _scheme(tester);
      expect(stepConnectors(tester), [
        (const Rect.fromLTWH(376, 15, 144, 2), scheme.primary),
        (const Rect.fromLTWH(184, 15, 144, 2), scheme.outlineVariant),
      ]);
    });

    testWidgets('vertical connector colours follow the done steps', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsStepper(
          steps: const [
            DsStep(title: 'Данные'),
            DsStep(title: 'Проверка'),
            DsStep(title: 'Готово'),
          ],
          currentIndex: 1,
          orientation: DsStepperOrientation.vertical,
        ),
        width: 560,
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(stepConnectors(tester).map((connector) => connector.$2), [
        scheme.primary,
        scheme.primary,
        scheme.outlineVariant,
        scheme.outlineVariant,
      ]);
    });

    testWidgets('next step, then upcoming steps', (tester) async {
      await pumpAction(
        tester,
        DsStepper(steps: four, currentIndex: 0),
        layout: _stretched,
      );
      expect(find.text('Current step'), findsOneWidget);
      expect(find.text('Next step'), findsOneWidget);
      expect(find.text('Upcoming'), findsNWidgets(2));
    });

    testWidgets('empty errorText falls back to the error status', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsStepper(
          steps: four,
          currentIndex: 1,
          hasError: true,
          errorText: '',
        ),
        layout: _stretched,
      );
      expect(find.text('Needs fixing'), findsOneWidget);
      await pumpAction(
        tester,
        DsStepper(steps: four, currentIndex: 1, errorText: 'Добавьте фото'),
        layout: _stretched,
      );
      expect(find.text('Добавьте фото'), findsNothing);
      expect(find.text('Current step'), findsOneWidget);
    });
  });

  testWidgets('StepIndicator announces its text as a live region', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpAction(
      tester,
      const DsStepIndicator(count: 3, currentIndex: 1),
      layout: _stretched,
    );
    expect(
      tester.getSemantics(find.text('Step 2 of 3')),
      isSemantics(label: 'Step 2 of 3', isLiveRegion: true),
    );
    handle.dispose();
  });
}
