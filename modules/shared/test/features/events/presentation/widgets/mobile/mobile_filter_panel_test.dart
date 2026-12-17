import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../common/filter_samples.dart';

const _apply = 'Показать 12 встреч';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

MobileFilterPanel _mobile({
  List<String>? log,
  bool canReset = true,
  bool canApply = true,
  String? subtitle = '5 групп · прокрутите список',
}) => MobileFilterPanel(
  title: 'Фильтры',
  subtitle: subtitle,
  content: eventFilters(log: log),
  resetLabel: 'Сбросить',
  onReset: canReset ? () => log?.add('reset') : null,
  applyLabel: _apply,
  onApply: canApply ? () => log?.add('apply') : null,
  onClose: () => log?.add('close'),
);

void main() {
  usePackageAssets();

  group('MobileFilterPanel', () {
    testWidgets('header, content, stacked Apply over Reset; callbacks', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(tester, bounded(_mobile(log: log)));
      expect(find.text('Фильтры'), findsOneWidget);
      expect(find.text('5 групп · прокрутите список'), findsOneWidget);
      final reset = tester.getRect(
        find.widgetWithText(DsButton, 'Сбросить'),
      );
      final apply = tester.getRect(find.widgetWithText(DsButton, _apply));
      expect(reset.top, apply.bottom + DsSpacing.spacing8);
      expect(reset.width, 408);
      expect(
        tester.widget<DsButton>(find.widgetWithText(DsButton, 'Сбросить')).type,
        DsButtonType.outlined,
      );
      // Actions stay at the bottom of the bounded panel; content scrolls.
      expect(reset.bottom, closeTo(16 + 720, 1));
      // Outer (idle) and body scroll views.
      expect(find.byType(SingleChildScrollView), findsNWidgets(2));
      await tester.tap(find.text('Сбросить'));
      await tester.tap(find.text(_apply));
      await tester.tap(find.bySemanticsLabel('Закрыть'));
      expect(log, ['reset', 'apply', 'close']);
    });

    testWidgets('without callbacks Reset and Apply are disabled; empty '
        'subtitle hides', (tester) async {
      await pumpProduct(
        tester,
        bounded(_mobile(canReset: false, canApply: false, subtitle: '')),
      );
      for (final label in ['Сбросить', _apply]) {
        expect(
          tester
              .widget<DsButton>(find.widgetWithText(DsButton, label))
              .onPressed,
          isNull,
        );
      }
      expect(find.text('5 групп · прокрутите список'), findsNothing);
      expect(
        () => MobileFilterPanel(
          title: _runtime(''),
          content: const SizedBox(),
          resetLabel: 'Сбросить',
          onReset: null,
          applyLabel: _apply,
          onApply: null,
          onClose: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('inside an expanded, not scrollable DsBottomSheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(440, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: SharedLocalizations.supportedLocales,
          locale: const Locale('ru'),
          home: Builder(
            builder: (context) => Center(
              child: DsButton(
                label: 'Фильтры',
                expand: false,
                onPressed: () => DsBottomSheet.show<void>(
                  context,
                  builder: (_) => DsBottomSheet<void>(
                    size: DsBottomSheetSize.expanded,
                    scrollable: false,
                    showClose: false,
                    child: _mobile(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Фильтры'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final apply = tester.getRect(find.widgetWithText(DsButton, _apply));
      expect(apply.bottom, lessThan(800));
      expect(apply.bottom, greaterThan(700));
      expect(apply.width, 440 - 32);
    });

    testWidgets('semantics: title header, Close named', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpProduct(tester, bounded(_mobile()));
      expect(
        tester.getSemantics(find.text('Фильтры')),
        isSemantics(isHeader: true, label: 'Фильтры'),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Закрыть')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('RTL: Close at the start-left; unbounded height hugs', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        bounded(_mobile()),
        direction: TextDirection.rtl,
      );
      final box = tester.getRect(find.byType(MobileFilterPanel));
      expect(
        tester.getRect(find.byType(DsIconButton)).left,
        closeTo(box.left, 1),
      );
      await pumpProduct(tester, _mobile());
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text(_apply), findsOneWidget);
    });

    testWidgets('short bound at text scale 2: everything scrolls', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        bounded(_mobile(), height: 240),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(find.byType(MobileFilterPanel));
      expect(box.height, 240);
      // The footer is below the bound: reach it by scrolling the panel.
      final apply = find.widgetWithText(DsButton, _apply);
      expect(tester.getRect(apply).top, greaterThan(box.bottom));
      await tester.drag(find.text('Фильтры'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(apply).bottom, lessThanOrEqualTo(box.bottom + 1));
      expect(tester.getRect(find.text('Фильтры')).bottom, lessThan(box.top));
    });

    productGoldens('mobile_filter_panel', () => bounded(_mobile()));
  });
}
