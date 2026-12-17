import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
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

  group('DsBottomSheet', () {
    testWidgets('Sheet Medium: handle, title, text, stacked actions; an '
        'action closes with its value; no close with actions', (tester) async {
      bool? result;
      await pumpOverlayHost(tester, (context) async {
        result = await DsBottomSheet.show<bool>(
          context,
          builder: (_) => const DsBottomSheet<bool>(
            title: _title,
            content: _text,
            primaryAction: DsOverlayAction(label: 'Удалить', value: true),
            secondaryAction: _cancel,
          ),
        );
      });
      await openOverlay(tester);
      final sheet = find.byType(DsBottomSheet<bool>);
      expect(surfaceOf(tester, sheet), scheme.surface);
      expect(find.text(_title), findsOneWidget);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      final primary = tester.getRect(
        find.widgetWithText(DsButton, 'Удалить'),
      );
      final secondary = tester.getRect(
        find.widgetWithText(DsButton, 'Отмена'),
      );
      expect(secondary.top, primary.bottom + 8);
      expect(primary.width, 390 - 48);
      expect(tester.getRect(sheet).bottom, 800);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
      expect(sheet, findsNothing);
    });

    testWidgets('close without actions; slot edge to edge', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => const DsBottomSheet<void>(
            title: _title,
            child: SizedBox(key: Key('slot'), height: 40),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.getRect(find.byKey(const Key('slot'))).width, 390);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<void>), findsNothing);
    });

    testWidgets('not dismissible: barrier, back and Escape keep it open', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<bool>(
          context,
          dismissible: false,
          builder: (_) => DsBottomSheet<bool>(
            title: _title,
            primaryAction: _confirm(),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<bool>), findsOneWidget);
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<bool>), findsNothing);
    });

    testWidgets('dismissible: the barrier closes it with null', (tester) async {
      var result = Object();
      await pumpOverlayHost(tester, (context) async {
        result = Object();
        result =
            await DsBottomSheet.show<bool>(
              context,
              builder: (_) => const DsBottomSheet<bool>(title: _title),
            ) ??
            'null';
      });
      await openOverlay(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result, 'null');
    });

    testWidgets('Expanded fills the height; the body scrolls', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => DsBottomSheet<void>(
            title: _title,
            size: DsBottomSheetSize.expanded,
            content: _long * 30,
            primaryAction: const DsOverlayAction(label: 'Готово'),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(find.byType(DsBottomSheet<void>));
      expect(rect.height, greaterThan(700));
      expect(find.text('Готово'), findsOneWidget);
      expect(tester.getRect(find.text('Готово')).bottom, lessThan(800));
    });

    testWidgets('Expanded, not scrollable: the slot gets the height and no '
        'Close of its own', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => DsBottomSheet<void>(
            size: DsBottomSheetSize.expanded,
            scrollable: false,
            child: ListView(
              children: [for (var i = 0; i < 80; i++) Text('$i')],
            ),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(tester.getSize(find.byType(ListView)).height, greaterThan(600));
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(
        () => DsBottomSheet<void>(
          scrollable: false,
          child: const Text(_title),
        ),
        throwsAssertionError,
        reason: 'medium size',
      );
      expect(
        () => DsBottomSheet<void>(
          title: _title,
          size: DsBottomSheetSize.expanded,
          type: DsBottomSheetType.alert,
          scrollable: false,
        ),
        throwsAssertionError,
        reason: 'alert',
      );
    });

    for (final tone in DsOverlayTone.values) {
      testWidgets('Alert ${tone.name}: badge, centred texts, Lowest', (
        tester,
      ) async {
        await pumpPanel(
          tester,
          SizedBox(
            width: 440,
            child: DsBottomSheet<bool>(
              type: DsBottomSheetType.alert,
              tone: tone,
              title: _title,
              content: _text,
              primaryAction: _confirm(),
              secondaryAction: _cancel,
            ),
          ),
        );
        final sheet = find.byType(DsBottomSheet<bool>);
        expect(surfaceOf(tester, sheet), scheme.surfaceContainerLowest);
        expect(
          find.byWidgetPredicate((w) => w is DsIcon && w.icon == tone.icon),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.text(_title)).textAlign,
          TextAlign.center,
        );
      });
    }

    testWidgets('rises above the keyboard', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => const DsBottomSheet<void>(
            title: _title,
            child: TextField(),
          ),
        ),
      );
      await openOverlay(tester);
      expect(
        tester.getRect(find.byType(DsBottomSheet<void>)).bottom,
        lessThanOrEqualTo(500),
      );
    });

    testWidgets('reduced motion opens without animation', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => const DsBottomSheet<void>(title: _title),
        ),
        reducedMotion: true,
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(find.byType(DsBottomSheet<void>)).bottom, 800);
    });
  });

  testWidgets('sheet at 320 and text scale 2: no overflow', (tester) async {
    await pumpOverlayHost(
      tester,
      (context) => DsBottomSheet.show<bool>(
        context,
        builder: (_) => DsBottomSheet<bool>(
          type: DsBottomSheetType.alert,
          title: _long,
          content: _long * 5,
          primaryAction: _confirm(),
          secondaryAction: _cancel,
        ),
      ),
      width: 320,
      textScale: 2,
    );
    await openOverlay(tester);
    expect(tester.takeException(), isNull);
  });

  group('DsPermissionDialog', () {
    for (final (tap, expected) in [
      ('Разрешить', true),
      ('Не сейчас', false),
      (null, null),
    ]) {
      testWidgets('${tap ?? 'barrier'} returns $expected', (tester) async {
        bool? result = !(expected ?? false);
        await pumpOverlayHost(tester, (context) async {
          result = await DsPermissionDialog.show(
            context,
            icon: DsIcons.camera,
            title: 'Разрешить Example доступ к камере?',
            description: 'Камера нужна, чтобы отсканировать QR встречи.',
            allowLabel: 'Разрешить',
            notNowLabel: 'Не сейчас',
          );
        });
        await openOverlay(tester);
        final panel = find.byType(DsPermissionDialog);
        expect(tester.getSize(panel).width, 320);
        expect(surfaceOf(tester, panel), scheme.surfaceContainerHigh);
        if (tap == null) {
          await tester.tapAt(const Offset(5, 5));
        } else {
          await tester.tap(find.text(tap));
        }
        await tester.pumpAndSettle();
        expect(result, expected);
      });
    }
  });
}
