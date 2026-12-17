import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  group('DsSplitButton', () {
    List<DsMenuItem> items(void Function(String) chosen) => [
      for (final label in ['Дублировать', 'Удалить'])
        DsMenuItem(
          label: label,
          icon: DsIcons.moreVert,
          destructive: label == 'Удалить',
          onSelected: () => chosen(label),
        ),
    ];

    testWidgets('main part fills the row, 4 dp gap, 48 dp menu button', (
      tester,
    ) async {
      var main = 0;
      await pumpAction(
        tester,
        SizedBox(
          width: 358,
          child: DsSplitButton(
            label: 'Сохранить',
            menuSemanticLabel: 'Ещё действия',
            onPressed: () => main++,
            menuItems: items((_) {}),
          ),
        ),
      );
      final primary = tester.getRect(find.byType(DsButton));
      final menuButton = tester.getRect(
        find.descendant(
          of: find.byType(DsIconButton),
          matching: actionFrame,
        ),
      );
      expect(primary.width, 358 - 4 - 48);
      expect(menuButton.size, const Size.square(48));
      expect(menuButton.left - primary.right, 4);

      await tester.tap(find.byType(DsButton));
      expect(main, 1);
    });

    testWidgets('the menu button opens the menu, expanded while open', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      String? chosen;
      await pumpAction(
        tester,
        DsSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: noop,
          menuItems: items((label) => chosen = label),
        ),
        width: 390,
        layout: (child) => Center(child: SizedBox(width: 358, child: child)),
      );
      expect(
        tester.getSemantics(find.byType(DsIconButton)),
        isSemantics(
          label: 'Ещё действия',
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      await tester.tap(find.byType(DsIconButton));
      await tester.pumpAndSettle();
      expect(find.byType(DsMenu), findsOneWidget);
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(DsIconButton).first),
        isSemantics(
          label: 'Ещё действия',
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(chosen, 'Удалить');
      expect(find.byType(DsMenu), findsNothing);
      semantics.dispose();
    });

    testWidgets('loading keeps the main part size and ignores taps', (
      tester,
    ) async {
      var main = 0;
      Future<void> pump({required bool loading}) => pumpAction(
        tester,
        DsSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: () => main++,
          menuItems: items((_) {}),
          loading: loading,
        ),
        layout: (child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      );
      await pump(loading: false);
      final idle = tester.getRect(find.byType(DsButton));
      await pump(loading: true);
      expect(tester.getRect(find.byType(DsButton)), idle);
      await tester.tap(find.byType(DsButton));
      expect(main, 0);
    });

    for (final (name, loading, onPressed) in [
      ('loading', true, noop),
      ('disabled', false, null),
    ]) {
      testWidgets('$name disables the menu part too', (tester) async {
        await pumpAction(
          tester,
          DsSplitButton(
            label: 'Сохранить',
            menuSemanticLabel: 'Ещё действия',
            onPressed: onPressed,
            menuItems: items((_) {}),
            loading: loading,
          ),
          layout: (child) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child],
          ),
        );
        expect(
          tester.widget<DsIconButton>(find.byType(DsIconButton)).onPressed,
          isNull,
        );
        await tester.tap(find.byType(DsIconButton), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(DsMenu), findsNothing);
      });
    }
  });

  group('DsButtonGroup', () {
    List<Widget> buttons() => [
      for (final label in ['Назад', 'Отмена', 'Далее'])
        DsButton(
          label: label,
          onPressed: noop,
          type: DsButtonType.outlined,
        ),
    ];

    testWidgets('horizontal: equal widths with 8 dp gaps at 358', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(width: 358, child: DsButtonGroup(children: buttons())),
      );
      final rects = [
        for (final element in tester.elementList(find.byType(DsButton)))
          tester.getRect(find.byWidget(element.widget)),
      ];
      const width = (358 - 2 * 8) / 3;
      for (final rect in rects) {
        expect(rect.width, closeTo(width, 0.01));
        expect(rect.height, 48);
      }
      expect(rects[1].left - rects[0].right, closeTo(8, 0.01));
      expect(rects[2].left - rects[1].right, closeTo(8, 0.01));
    });

    testWidgets('vertical: stacked full width with 8 dp gaps', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(
          width: 358,
          child: DsButtonGroup(
            orientation: DsButtonGroupOrientation.vertical,
            children: buttons(),
          ),
        ),
      );
      final rects = [
        for (final element in tester.elementList(find.byType(DsButton)))
          tester.getRect(find.byWidget(element.widget)),
      ];
      for (final rect in rects) {
        expect(rect.width, 358);
      }
      expect(rects[1].top - rects[0].bottom, 8);
      expect(rects[2].top - rects[1].bottom, 8);
    });
  });
}
