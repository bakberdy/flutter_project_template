import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

const _dot = DsBadge.dot(
  size: DsBadgeSize.small,
  tone: DsBadgeTone.error,
  semanticLabel: 'Has updates',
);

void main() {
  usePackageAssets();

  final bar = find.byType(BottomNavigation);
  final items = find.byType(DsNavigationItem);

  Future<void> pumpBar(
    WidgetTester tester, {
    int? selected = 0,
    ValueChanged<int>? onSelected,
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
      destinations: destinations ?? mainDestinations(notificationsBadge: _dot),
      selectedIndex: selected,
      onSelected: onSelected ?? (_) {},
    ),
  );

  Rect background(WidgetTester tester) => tester.getRect(
    find.descendant(of: bar, matching: find.byType(DecoratedBox)).first,
  );

  group('layout', () {
    testWidgets('440 wide: a 408 bar 16 from the edges, 80 high', (
      tester,
    ) async {
      await pumpBar(tester);
      final rect = background(tester);
      expect(rect, const Rect.fromLTWH(16, 900 - 16 - 80, 408, 80));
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
      expect(
        decoration.color,
        DsTheme.light().colorScheme.surfaceContainerLowest,
      );
      expect(
        decoration.shadows,
        DsTheme.light().extension<DsElevations>()?.level2,
      );
      expect(items, findsNWidgets(3));
      final widths = [
        for (var i = 0; i < 3; i++) tester.getSize(items.at(i)).width,
      ];
      expect(widths, everyElement(closeTo((408 - 16) / 3, 0.01)));
    });

    testWidgets('selected destination and outline / filled icons', (
      tester,
    ) async {
      await pumpBar(tester, selected: 2);
      final shown = tester
          .widgetList<DsNavigationItem>(items)
          .map((item) => item.selected)
          .toList();
      expect(shown, [false, false, true]);
    });

    testWidgets('nothing selected selects nothing', (tester) async {
      await pumpBar(tester, selected: null);
      expect(
        tester.widgetList<DsNavigationItem>(items).any((i) => i.selected),
        isFalse,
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

    testWidgets('below 320 the margins shrink to keep 288; below 288 the bar '
        'fills the width', (tester) async {
      await pumpBar(tester, size: const Size(300, 700));
      expect(background(tester).width, 288);
      await pumpBar(tester, size: const Size(240, 700));
      expect(tester.takeException(), isNull);
      expect(background(tester).width, 240);
    });

    testWidgets('320 × text scale 2: the row grows, nothing overflows', (
      tester,
    ) async {
      await pumpBar(tester, size: const Size(320, 700), textScale: 2);
      expect(tester.takeException(), isNull);
      final rect = background(tester);
      expect(rect.height, greaterThan(80));
      expect(rect.bottom, 700 - 16);
      for (var i = 0; i < 3; i++) {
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

    for (final (width, scale) in [(402.0, 1.0), (360.0, 1.0), (360.0, 2.0)]) {
      testWidgets('$width wide, text scale $scale: a one-word label is not '
          'broken and its icon stays level', (tester) async {
        await pumpBar(tester, size: Size(width, 800), textScale: scale);
        expect(tester.takeException(), isNull);
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Notifications'),
            matching: find.byType(RichText),
          ),
        );
        expect(text.didExceedMaxLines, isFalse);
        final label = tester.getRect(find.text('Notifications'));
        final item = tester.getRect(items.at(1));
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
        for (var i = 0; i < 3; i++) {
          expect(iconTop(i), moreOrLessEquals(iconTop(1)));
        }
      });
    }
  });

  group('behaviour', () {
    testWidgets('taps report destinations, also the selected one', (
      tester,
    ) async {
      final taps = <int>[];
      await pumpBar(tester, onSelected: taps.add);
      await tester.tap(find.text('Profile'));
      await tester.tap(find.text('Home'));
      expect(taps, [2, 0]);
    });

    testWidgets('a disabled destination ignores taps', (tester) async {
      final taps = <int>[];
      await pumpBar(
        tester,
        onSelected: taps.add,
        destinations: [
          mainDestinations().first,
          const DsNavigationDestination(
            label: 'Profile',
            icon: DsIcons.profileOutline,
            selectedIcon: DsIcons.profileFilled,
            enabled: false,
          ),
        ],
      );
      await tester.tap(find.text('Profile'));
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
        node('Home').requestFocus();
        await tester.pump();
        final forward = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final back = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        await pressKey(tester, forward);
        expect(node('Notifications').hasFocus, isTrue, reason: direction.name);
        await pressKey(tester, forward);
        expect(node('Profile').hasFocus, isTrue, reason: direction.name);
        await pressKey(tester, back);
        await pressKey(tester, back);
        expect(node('Home').hasFocus, isTrue, reason: direction.name);
      }
    });

    testWidgets('semantics: navigation group, selected buttons, badges', (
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
        tester.getSemantics(find.text('Home')),
        isSemantics(
          label: 'Home',
          isButton: true,
          isSelected: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Notifications')).label,
        'Notifications\nHas updates',
      );
      handle.dispose();
    });
  });
}
