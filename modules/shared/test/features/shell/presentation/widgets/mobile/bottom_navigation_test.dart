import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/shell/presentation/widgets/mobile/internal/bottom_navigation_shape.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

const _dot = DsBadge.dot(
  size: DsBadgeSize.small,
  tone: DsBadgeTone.error,
  semanticLabel: 'Есть новое',
);

void main() {
  usePackageAssets();

  final bar = find.byType(BottomNavigation);
  final items = find.byType(DsNavigationItem);
  final create = find.byType(DsCreateDestination);
  final circle = find.descendant(
    of: create,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is SizedBox && widget.width == 64 && widget.height == 64,
    ),
  );

  Future<void> pumpBar(
    WidgetTester tester, {
    int? selected = 0,
    ValueChanged<int>? onSelected,
    VoidCallback? onCreate,
    bool create = true,
    List<DsNavigationDestination>? destinations,
    Size size = const Size(440, 900),
    EdgeInsets padding = EdgeInsets.zero,
    EdgeInsets viewInsets = EdgeInsets.zero,
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    padding: padding,
    viewInsets: viewInsets,
    direction: direction,
    textScale: textScale,
    bottom: BottomNavigation(
      destinations:
          destinations ??
          mainDestinations(eventsBadge: _dot, notificationsBadge: _dot),
      selectedIndex: selected,
      onSelected: onSelected ?? (_) {},
      createLabel: create ? 'Создать' : null,
      onCreate: create ? onCreate ?? () {} : null,
    ),
  );

  Rect background(WidgetTester tester) => tester.getRect(
    find.descendant(of: bar, matching: find.byType(DecoratedBox)).first,
  );

  group('layout', () {
    testWidgets('a label that wraps to two lines makes the bar taller', (
      tester,
    ) async {
      await pumpBar(tester);
      expect(background(tester).height, greaterThan(108));
    });

    for (final (width, scale) in [(402.0, 1.0), (360.0, 1.0), (360.0, 2.0)]) {
      testWidgets('$width wide, text scale $scale: a one-word label is not '
          'broken and its icon stays level', (tester) async {
        const labels = ['Feed', 'Plans', 'Notifications', 'Profile'];
        await pumpBar(
          tester,
          size: Size(width, 800),
          textScale: scale,
          destinations: [
            for (final (index, destination) in mainDestinations().indexed)
              DsNavigationDestination(
                label: labels[index],
                icon: destination.icon,
                selectedIcon: destination.selectedIcon,
              ),
          ],
        );
        expect(tester.takeException(), isNull);
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Notifications'),
            matching: find.byType(RichText),
          ),
        );
        expect(text.didExceedMaxLines, isFalse);
        final label = tester.getRect(find.text('Notifications'));
        final item = tester.getRect(items.at(2));
        expect(label.left, greaterThanOrEqualTo(item.left - 0.01));
        expect(label.right, lessThanOrEqualTo(item.right + 0.01));
        double iconTop(int index) => tester
            .getRect(
              find.descendant(
                of: items.at(index),
                matching: find.byType(DsIcon),
              ),
            )
            .top;
        for (var i = 0; i < 4; i++) {
          expect(iconTop(i), moreOrLessEquals(iconTop(2)));
        }
      });
    }

    testWidgets('440 wide: 408 bar 16 from the edges, 108 high, ⊕ centred', (
      tester,
    ) async {
      // One-line labels: the bar keeps the 108 of the Figma frame.
      await pumpBar(
        tester,
        destinations: [
          for (final (index, destination) in mainDestinations().indexed)
            DsNavigationDestination(
              label: const ['Лента', 'Планы', 'Пуши', 'Я'][index],
              icon: destination.icon,
              selectedIcon: destination.selectedIcon,
            ),
        ],
      );
      final rect = background(tester);
      expect(rect, const Rect.fromLTWH(16, 900 - 16 - 108, 408, 108));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: bar,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      final scheme = DsTheme.light().colorScheme;
      expect(decoration.color, scheme.surfaceContainerLowest);
      expect(decoration.shape, const BottomNavigationShape(bump: true));
      expect(
        decoration.shadows,
        DsTheme.light().extension<DsElevations>()?.level2,
      );
      final create = tester.getRect(circle);
      expect(create.size, const Size(64, 64));
      expect(create.center.dx, 220);
      expect(create.top, rect.top + 4);
      final label = tester.getRect(find.text('Создать'));
      expect(label.top, rect.top + 78);
      expect(label.center.dx, 220);
      // Four items: two before and two after the 72 slot.
      expect(items, findsNWidgets(4));
      final widths = [
        for (var i = 0; i < 4; i++) tester.getSize(items.at(i)).width,
      ];
      expect(widths, everyElement(closeTo((408 - 16 - 72) / 4, 0.01)));
      expect(
        tester.getTopLeft(items.at(2)).dx - tester.getTopRight(items.at(1)).dx,
        72,
      );
      // Items row 64 high at y 36 of the frame.
      expect(tester.getCenter(items.first).dy, rect.top + 36 + 32);
    });

    testWidgets('selected destination and outline / filled icons', (
      tester,
    ) async {
      await pumpBar(tester, selected: 3);
      final shown = tester
          .widgetList<DsNavigationItem>(items)
          .map((item) => item.selected)
          .toList();
      expect(shown, [false, false, false, true]);
      expect(
        tester
            .widgetList<DsNavigationItem>(items)
            .every((i) => i.layout == DsNavigationItemLayout.vertical),
        isTrue,
      );
    });

    testWidgets('wide screen: at most 480, centred; 320: no overflow', (
      tester,
    ) async {
      await pumpBar(tester, size: const Size(800, 900));
      final rect = background(tester);
      expect(rect.width, 480);
      expect(rect.center.dx, 400);
      await pumpBar(tester, size: const Size(320, 700));
      expect(background(tester).width, 288);
    });

    testWidgets('320 × text scale 2: the row grows, nothing overflows', (
      tester,
    ) async {
      await pumpBar(tester, size: const Size(320, 700), textScale: 2);
      expect(tester.takeException(), isNull);
      final rect = background(tester);
      expect(rect.height, greaterThan(108));
      expect(rect.bottom, 700 - 16);
      for (var i = 0; i < 4; i++) {
        final item = tester.getRect(items.at(i));
        expect(rect.contains(item.topLeft), isTrue);
        expect(rect.contains(item.bottomRight - const Offset(1, 1)), isTrue);
      }
    });

    testWidgets('text stops growing at the bar maximum scale, so slots never '
        'collide', (tester) async {
      await pumpBar(tester, size: const Size(402, 874), textScale: 1.3);
      final capped = background(tester);
      await pumpBar(tester, size: const Size(402, 874), textScale: 3);
      expect(tester.takeException(), isNull);
      expect(background(tester), capped);
      expect(
        MediaQuery.textScalerOf(tester.element(items.first)).scale(10),
        13,
      );
    });

    testWidgets('below 320 the margins shrink to keep 288; below 288 the '
        'bar fills the width and keeps a valid bump', (tester) async {
      await pumpBar(tester, size: const Size(300, 700));
      expect(background(tester).width, 288);
      await pumpBar(tester, size: const Size(240, 700));
      expect(tester.takeException(), isNull);
      expect(background(tester).width, 240);
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: bar,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(decoration.shape, const BottomNavigationShape(bump: true));
      await pumpBar(tester, size: const Size(180, 700));
      expect(tester.takeException(), isNull);
      final narrow =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: bar,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(narrow.shape, const BottomNavigationShape(bump: false));
    });

    testWidgets('no ⊕: no bump, 80 high; nothing selected', (tester) async {
      await pumpBar(
        tester,
        create: false,
        selected: null,
        destinations: [mainDestinations().first, mainDestinations().last],
      );
      expect(create, findsNothing);
      expect(background(tester).height, 80);
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: bar,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(decoration.shape, const BottomNavigationShape(bump: false));
      expect(
        tester.widgetList<DsNavigationItem>(items).any((i) => i.selected),
        isFalse,
      );
    });

    testWidgets('odd counts: ⊕ stays centred and overlaps nothing', (
      tester,
    ) async {
      for (final count in [1, 3]) {
        await pumpBar(
          tester,
          destinations: mainDestinations().take(count).toList(),
        );
        final slot = tester.getRect(create);
        expect(slot.center.dx, 220, reason: '$count');
        expect(slot.width, 72, reason: '$count');
        for (var i = 0; i < count; i++) {
          final item = tester.getRect(items.at(i));
          expect(
            item.right <= slot.left || item.left >= slot.right,
            isTrue,
            reason: '$count: item $i',
          );
        }
      }
    });

    testWidgets('a long ⊕ label stays in its 72 slot, ellipsized', (
      tester,
    ) async {
      await pumpShell(
        tester,
        bottom: BottomNavigation(
          destinations: mainDestinations(),
          selectedIndex: 0,
          onSelected: (_) {},
          createLabel: 'Создать новую встречу',
          onCreate: () {},
        ),
      );
      final label = tester.getRect(find.text('Создать новую встречу'));
      final slot = tester.getRect(create);
      expect(label.left, greaterThanOrEqualTo(slot.left));
      expect(label.right, lessThanOrEqualTo(slot.right));
      final text = tester.widget<Text>(find.text('Создать новую встречу'));
      expect(text.overflow, TextOverflow.ellipsis);
    });

    test('label and callback of ⊕ come together', () {
      expect(
        () => BottomNavigation(
          destinations: mainDestinations(),
          selectedIndex: 0,
          onSelected: (_) {},
          createLabel: 'Создать',
        ),
        throwsAssertionError,
      );
      expect(
        () => BottomNavigation(
          destinations: mainDestinations(),
          selectedIndex: 0,
          onSelected: (_) {},
          onCreate: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('bump path rises to the top in the middle only', (
      tester,
    ) async {
      const shape = BottomNavigationShape(bump: true);
      final path = shape.getOuterPath(const Rect.fromLTWH(0, 0, 408, 108));
      expect(path.contains(const Offset(204, 2)), isTrue);
      expect(path.contains(const Offset(40, 20)), isFalse);
      expect(path.contains(const Offset(40, 40)), isTrue);
      const flat = BottomNavigationShape(bump: false);
      expect(
        flat
            .getOuterPath(const Rect.fromLTWH(0, 0, 408, 80))
            .contains(const Offset(204, 2)),
        isTrue,
      );
    });
  });

  group('behaviour', () {
    testWidgets('taps report destinations (also the selected one) and ⊕', (
      tester,
    ) async {
      final taps = <int>[];
      var created = 0;
      await pumpBar(tester, onSelected: taps.add, onCreate: () => created++);
      await tester.tap(find.text('Профиль'));
      await tester.tap(find.text('Лента'));
      await tester.tap(circle);
      await tester.tap(find.text('Создать'));
      expect(taps, [3, 0]);
      expect(created, 2);
    });

    testWidgets('disabled destination ignores taps', (tester) async {
      final taps = <int>[];
      await pumpBar(
        tester,
        onSelected: taps.add,
        destinations: [
          mainDestinations().first,
          const DsNavigationDestination(
            label: 'Профиль',
            icon: DsIcons.profileOutline,
            selectedIcon: DsIcons.profileFilled,
            enabled: false,
          ),
        ],
      );
      await tester.tap(find.text('Профиль'));
      expect(taps, isEmpty);
    });

    testWidgets('safe area: 16 above the bottom padding', (tester) async {
      await pumpBar(tester, padding: const EdgeInsets.only(bottom: 34));
      expect(background(tester).bottom, 900 - 34 - 16);
    });

    testWidgets('keyboard open: nothing drawn, no space taken', (tester) async {
      await pumpBar(tester, viewInsets: const EdgeInsets.only(bottom: 300));
      expect(items, findsNothing);
      expect(tester.getSize(bar).height, 0);
    });

    testWidgets('→ / ← move focus along the bar, mirrored in RTL', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpBar(tester, direction: direction);
        FocusNode node(String label) =>
            Focus.of(tester.element(find.text(label)));
        node('Лента').requestFocus();
        await tester.pump();
        final forward = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final back = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        await pressKey(tester, forward);
        expect(node('Мои встречи').hasFocus, isTrue, reason: direction.name);
        await pressKey(tester, forward);
        // ⊕ sits between My events and Notifications.
        expect(node('Мои встречи').hasFocus, isFalse);
        await pressKey(tester, forward);
        expect(node('Уведомления').hasFocus, isTrue, reason: direction.name);
        await pressKey(tester, back);
        await pressKey(tester, back);
        await pressKey(tester, back);
        await pressKey(tester, back);
        expect(node('Лента').hasFocus, isTrue, reason: direction.name);
      }
    });

    testWidgets('semantics: navigation group, selected buttons, badges, ⊕', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBar(tester);
      final group = tester.getSemantics(
        find.descendant(of: bar, matching: find.byType(Semantics)).first,
      );
      expect(group.role, SemanticsRole.navigation);
      expect(group.label, 'Main navigation');
      expect(
        tester.getSemantics(find.text('Лента')),
        isSemantics(
          label: 'Лента',
          isButton: true,
          isSelected: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Мои встречи')).label,
        'Мои встречи\nЕсть новое',
      );
      expect(
        tester.getSemantics(find.text('Создать')),
        isSemantics(
          label: 'Создать',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });
  });
}
