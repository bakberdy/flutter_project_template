import 'dart:ui';

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/overlays/overlay_harness.dart';
import '../../support/package_assets.dart';

const _title = 'Удалить встречу?';
const _text = 'Участники получат уведомление об отмене.';
const _long =
    'Подтвердить участие во встрече и отправить уведомление организатору '
    'со всеми подробностями';

DsOverlayAction<bool> _confirm({bool destructive = false}) =>
    DsOverlayAction(label: 'Удалить', value: true, destructive: destructive);
const _cancel = DsOverlayAction<bool>(label: 'Отмена', value: false);

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  Color? surfaceOf(WidgetTester tester, Finder panel) => tester
      .widget<Material>(
        find.descendant(of: panel, matching: find.byType(Material)).first,
      )
      .color;

  group('DsDialog', () {
    testWidgets('Escape still closes after the browser dropped the focus', (
      tester,
    ) async {
      await pumpOverlayHost(tester, (context) async {
        await DsDialog.show<bool>(
          context,
          builder: (_) => DsDialog<bool>(
            title: _title,
            primaryAction: _confirm(),
            child: const TextField(autofocus: true),
          ),
        );
      }, width: 1280);
      await openOverlay(tester);

      // The input goes away under the browser focus: Flutter is told the
      // view lost it and parks the focus above the dialog.
      tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: tester.view.viewId,
          state: ViewFocusState.unfocused,
          direction: ViewFocusDirection.undefined,
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(DsDialog<bool>), findsNothing);
    });

    testWidgets('Standard: header with close, actions side by side, '
        'secondary at the start; Escape closes', (tester) async {
      bool? result = true;
      await pumpOverlayHost(tester, (context) async {
        result = await DsDialog.show<bool>(
          context,
          builder: (_) => DsDialog<bool>(
            title: _title,
            description: _text,
            primaryAction: _confirm(destructive: true),
            secondaryAction: _cancel,
          ),
        );
      }, width: 1280);
      await openOverlay(tester);
      final dialog = find.byType(DsDialog<bool>);
      expect(tester.getSize(dialog).width, 560);
      expect(surfaceOf(tester, dialog), scheme.surface);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      final primary = tester.getRect(
        find.widgetWithText(DsButton, 'Удалить'),
      );
      final secondary = tester.getRect(
        find.widgetWithText(DsButton, 'Отмена'),
      );
      expect(secondary.right + 12, primary.left);
      expect(primary.width, secondary.width);
      expect(
        tester.widget<DsButton>(find.widgetWithText(DsButton, 'Удалить')).tone,
        DsActionTone.destructive,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(result, isNull);
    });

    testWidgets('long labels stack, the primary on top', (tester) async {
      await pumpPanel(
        tester,
        const DsDialog<bool>(
          title: _title,
          primaryAction: DsOverlayAction(label: _long, value: true),
          secondaryAction: _cancel,
        ),
        width: 600,
      );
      final primary = tester.getRect(find.widgetWithText(DsButton, _long));
      final secondary = tester.getRect(
        find.widgetWithText(DsButton, 'Отмена'),
      );
      expect(secondary.top, primary.bottom + 12);
      expect(primary.width, secondary.width);
    });

    testWidgets('Long fills the height, the content scrolls', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsDialog.show<void>(
          context,
          builder: (_) => DsDialog<void>(
            title: _title,
            length: DsDialogLength.long,
            child: Text(_long * 40),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsDialog<void>)).height, 800 - 48);
    });

    testWidgets('Long, not scrollable: a list child gets the height', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsDialog.show<void>(
          context,
          builder: (_) => DsDialog<void>(
            title: _title,
            length: DsDialogLength.long,
            scrollable: false,
            child: ListView(
              children: [for (var i = 0; i < 50; i++) Text('$i')],
            ),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ListView)).height, greaterThan(500));
    });

    testWidgets('Alert: 400 wide, Lowest, badge, no close', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsAlert.show<bool>(
          context,
          title: _title,
          description: _text,
          tone: DsOverlayTone.error,
          primaryAction: _confirm(destructive: true),
          secondaryAction: _cancel,
        ),
        width: 1280,
      );
      await openOverlay(tester);
      final dialog = find.byType(DsDialog<bool>);
      expect(dialog, findsOneWidget);
      expect(tester.getSize(dialog).width, 400);
      expect(surfaceOf(tester, dialog), scheme.surfaceContainerLowest);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.statusError,
        ),
        findsOneWidget,
      );
    });

    testWidgets('320 wide at text scale 2: no overflow', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsDialog.show<bool>(
          context,
          builder: (_) => DsDialog<bool>(
            title: _long,
            description: _long * 5,
            primaryAction: _confirm(),
            secondaryAction: _cancel,
          ),
        ),
        width: 320,
        textScale: 2,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsDialog<bool>)).width, 272);
    });
  });

  group('DsDrawer', () {
    for (final direction in TextDirection.values) {
      testWidgets('slides in at the end edge (${direction.name}), 480 wide, '
          'full height', (tester) async {
        await pumpOverlayHost(
          tester,
          (context) => DsDrawer.show<void>(
            context,
            builder: (_) => const DsDrawer<void>(
              title: 'Детали встречи',
              child: Text(_text),
            ),
          ),
          width: 1280,
          textDirection: direction,
        );
        await openOverlay(tester);
        final rect = tester.getRect(find.byType(DsDrawer<void>));
        expect(rect.size, const Size(480, 800));
        expect(
          direction == TextDirection.ltr ? rect.right : rect.left,
          direction == TextDirection.ltr ? 1280 : 0,
        );
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(DsDrawer<void>), findsNothing);
      });
    }

    testWidgets('loading shows progress and disables the primary', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        const SizedBox(
          height: 700,
          child: DsDrawer<void>(
            title: 'Детали встречи',
            loading: true,
            primaryAction: DsOverlayAction(label: 'Сохранить'),
            secondaryAction: DsOverlayAction(label: 'Отмена'),
            child: Text(_text),
          ),
        ),
        width: 600,
      );
      expect(find.byType(DsProgress), findsOneWidget);
      expect(find.text(_text), findsNothing);
      expect(
        tester
            .widget<DsButton>(find.widgetWithText(DsButton, 'Сохранить'))
            .onPressed,
        isNull,
      );
    });
  });
}
