import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../common/filter_samples.dart';

DesktopFilterPanel _desktop({
  List<String>? log,
  String status = 'all',
  bool canReset = true,
}) => DesktopFilterPanel(
  title: 'Фильтры',
  subtitle: '1 группа',
  content: statusFilter(log: log, selected: status),
  resetLabel: 'Сбросить',
  onReset: canReset ? () => log?.add('reset') : null,
  applyLabel: 'Применить',
  onApply: () => log?.add('apply'),
  onClose: () => log?.add('close'),
);

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  group('DesktopFilterPanel', () {
    testWidgets('show: over the page at the end edge, close returns focus', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        Builder(
          builder: (context) => DsButton(
            label: 'open',
            onPressed: () => DesktopFilterPanel.show(
              context,
              semanticLabel: 'Фильтры',
              builder: (context, close) => DesktopFilterPanel(
                title: 'Фильтры',
                content: const Text('content'),
                resetLabel: 'Сбросить',
                onReset: null,
                applyLabel: 'Применить',
                onApply: close,
                onClose: close,
              ),
            ),
          ),
        ),
        width: 1200,
      );
      final page = tester.getRect(find.text('open'));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byType(DesktopFilterPanel));
      final window = tester.getRect(find.byType(Navigator).first);
      expect(panel.right, window.right);
      expect(panel.top, window.top);
      expect(panel.bottom, window.bottom);
      // The page behind keeps its layout.
      expect(tester.getRect(find.text('open')), page);

      await tester.tap(find.text('Применить'));
      await tester.pumpAndSettle();
      expect(find.byType(DesktopFilterPanel), findsNothing);
    });

    testWidgets('Surface, Corner/Large, padding 24; actions side by side', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(tester, bounded(_desktop(log: log)), width: 520);
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(DesktopFilterPanel),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, scheme.surface);
      expect(material.shape, DsShape.shapeLarge);
      final reset = tester.getRect(
        find.widgetWithText(DsButton, 'Сбросить'),
      );
      final apply = tester.getRect(
        find.widgetWithText(DsButton, 'Применить'),
      );
      expect(apply.left, reset.right + DsSpacing.spacing12);
      expect(reset.width, apply.width);
      expect(reset.left, 16 + 24);
      await tester.tap(find.text('Заблокированные'));
      await tester.tap(find.text('Сбросить'));
      await tester.tap(find.text('Применить'));
      await tester.tap(find.bySemanticsLabel('Закрыть'));
      expect(log, ['status blocked', 'reset', 'apply', 'close']);
    });

    testWidgets('a null onReset disables Reset', (tester) async {
      final log = <String>[];
      await pumpProduct(
        tester,
        bounded(_desktop(log: log, canReset: false)),
        width: 520,
      );
      expect(
        tester
            .widget<DsButton>(find.widgetWithText(DsButton, 'Сбросить'))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Сбросить'), warnIfMissed: false);
      expect(log, isEmpty);
    });

    testWidgets('unbounded width 520; 320 × 2 does not overflow', (
      tester,
    ) async {
      await pumpProduct(tester, bounded(_desktop()), width: null);
      expect(tester.getSize(find.byType(DesktopFilterPanel)).width, 520);
      await pumpProduct(tester, bounded(_desktop()), width: 320, textScale: 2);
      expect(tester.takeException(), isNull);
    });

    productGoldens(
      'desktop_filter_panel',
      () => bounded(_desktop(status: 'blocked'), height: 480),
      width: 520,
    );
  });

  group('AdminUserFilterContent', () {
    testWidgets('status as choice chips: one selected, announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await pumpProduct(tester, statusFilter(log: log, selected: 'active'));
      final chips = tester
          .widgetList<DsChoiceChip>(find.byType(DsChoiceChip))
          .toList();
      expect(chips.map((chip) => chip.label), [
        'Все статусы',
        'Активные',
        'Заблокированные',
      ]);
      expect(chips.where((chip) => chip.selected), hasLength(1));
      expect(
        tester.getSemantics(find.text('Активные')),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
      var group = tester.getSemantics(find.text('Активные')).parent;
      while (group != null && group.label != 'Статус участника') {
        group = group.parent;
      }
      expect(group, isNotNull, reason: 'chips announced as the status group');
      await tester.tap(find.text('Все статусы'));
      // The selected status reports nothing again.
      await tester.tap(find.text('Активные'));
      expect(log, ['status all']);
      for (final forbidden in ['Пол', 'Возраст']) {
        expect(find.text(forbidden), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('unknown status asserts', (tester) async {
      await pumpProduct(
        tester,
        bounded(statusFilter(selected: 'deleted'), height: 100),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });
}
