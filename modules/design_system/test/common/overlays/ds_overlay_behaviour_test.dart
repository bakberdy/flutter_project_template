import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'overlay_harness.dart';

const _title = 'Удалить встречу?';

void main() {
  usePackageAssets();

  group('actions', () {
    testWidgets('onPressed runs, then the overlay closes with the value', (
      tester,
    ) async {
      final log = <String>[];
      await pumpOverlayHost(tester, (context) async {
        final value = await DsBottomSheet.show<int>(
          context,
          builder: (_) => DsBottomSheet<int>(
            title: _title,
            primaryAction: DsOverlayAction(
              label: 'Да',
              value: 7,
              onPressed: () => log.add('pressed'),
            ),
          ),
        );
        log.add('closed $value');
      });
      await openOverlay(tester);
      await tester.tap(find.text('Да'));
      await tester.pumpAndSettle();
      expect(log, ['pressed', 'closed 7']);
    });

    testWidgets('closes: false runs onPressed and stays open', (tester) async {
      var pressed = 0;
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => DsBottomSheet<void>(
            title: _title,
            primaryAction: DsOverlayAction(
              label: 'Проверить',
              closes: false,
              onPressed: () => pressed++,
            ),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tap(find.text('Проверить'));
      await tester.pumpAndSettle();
      expect(pressed, 1);
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
    });

    testWidgets('loading ignores taps', (tester) async {
      var pressed = 0;
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => DsBottomSheet<void>(
            title: _title,
            primaryAction: DsOverlayAction(
              label: 'Проверить',
              loading: true,
              onPressed: () => pressed++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find.byType(DsButton),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(pressed, 0);
      expect(find.byType(DsBottomSheet<void>), findsOneWidget);
    });

    testWidgets('an action that pushes a route closes only its overlay', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (sheetContext) => DsBottomSheet<void>(
            title: _title,
            primaryAction: DsOverlayAction(
              label: 'Дальше',
              onPressed: () => Navigator.of(sheetContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('next page')),
                ),
              ),
            ),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tap(find.text('Дальше'));
      await tester.pumpAndSettle();
      expect(find.text('next page'), findsOneWidget);
      expect(find.byType(DsBottomSheet<void>), findsNothing);
    });

    testWidgets('a second tap while closing does not close the page below', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsBottomSheet.show<void>(
          context,
          builder: (_) => const DsBottomSheet<void>(
            title: _title,
            primaryAction: DsOverlayAction(label: 'Да'),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tap(find.text('Да'));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.text('Да'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('navigators', () {
    Future<void> pumpNested(
      WidgetTester tester,
      void Function(BuildContext) open, {
      double width = 390,
    }) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: const Key('nested'),
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: Builder(
                        builder: (context) => GestureDetector(
                          onTap: () => open(context),
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(key: Key('tab bar'), height: 80),
            ],
          ),
        ),
      );
    }

    bool onRoot(WidgetTester tester, Finder panel) => find
        .descendant(
          of: find.byKey(const Key('nested')),
          matching: panel,
        )
        .evaluate()
        .isEmpty;

    for (final root in [true, false]) {
      testWidgets('sheet with useRootNavigator $root', (tester) async {
        await pumpNested(
          tester,
          (context) => DsBottomSheet.show<void>(
            context,
            useRootNavigator: root,
            builder: (_) => const DsBottomSheet<void>(title: _title),
          ),
        );
        await openOverlay(tester);
        final sheet = find.byType(DsBottomSheet<void>);
        expect(onRoot(tester, sheet), root);
        expect(tester.getRect(sheet).bottom, root ? 800 : 720);
      });
    }

    testWidgets('menu with useRootNavigator opens on the root', (
      tester,
    ) async {
      await pumpNested(
        tester,
        (context) => DsMenu.show(
          context,
          useRootNavigator: true,
          items: [
            DsMenuItem(
              label: 'Изменить',
              icon: DsIcons.pencil,
              onSelected: () {},
            ),
          ],
        ),
      );
      await openOverlay(tester);
      expect(onRoot(tester, find.byType(DsMenu)), isTrue);
    });

    testWidgets('alert sheet opens on the root by default', (tester) async {
      await pumpNested(
        tester,
        (context) => DsAlert.show<void>(
          context,
          title: _title,
          primaryAction: const DsOverlayAction(label: 'OK'),
        ),
      );
      await openOverlay(tester);
      expect(onRoot(tester, find.byType(DsBottomSheet<void>)), isTrue);
    });
  });

  group('popover', () {
    testWidgets('follows its anchor when the window changes', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => DsPopover.show<void>(
          context,
          builder: (_) => const Text('Подробности'),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      final before = tester.getRect(find.byType(DsPopover)).center.dx;
      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byType(DsPopover)).center.dx;
      expect(after, closeTo(500, 2));
      expect(before, closeTo(640, 2));
    });

    testWidgets('a surface too narrow for the pointer gets none', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => DsPopover.show<void>(
          context,
          builder: (_) => const SizedBox(width: 10, height: 10),
          padded: false,
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      final arrows = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(CustomMultiChildLayout),
              matching: find.byType(CustomPaint),
            ),
          )
          .where((paint) => paint.painter != null);
      for (final arrow in arrows) {
        expect(
          tester.getSize(find.byWidget(arrow)),
          Size.zero,
        );
      }
    });

    testWidgets('a window smaller than its insets still lays out', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 500, bottom: 500);
      addTearDown(tester.view.resetPadding);
      await pumpOverlayHost(
        tester,
        (context) => DsPopover.show<void>(
          context,
          builder: (_) => const Text('Подробности'),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(DsPopover), findsOneWidget);
    });
  });

  group('split button', () {
    testWidgets('stays enabled while open, ignores a second tap, focus '
        'returns on close', (tester) async {
      var shown = 0;
      await pumpPanel(
        tester,
        SizedBox(
          width: 358,
          child: DsSplitButton(
            label: 'Сохранить',
            menuSemanticLabel: 'Ещё',
            onPressed: () {},
            menuItems: [
              DsMenuItem(
                label: 'Черновик',
                icon: DsIcons.pencil,
                onSelected: () => shown++,
              ),
            ],
          ),
        ),
        width: 390,
      );
      await tester.tap(find.byType(DsIconButton));
      await tester.pump();
      expect(
        tester.widget<DsIconButton>(find.byType(DsIconButton).first).onPressed,
        isNotNull,
      );
      await tester.pumpAndSettle();
      expect(find.byType(DsMenu), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(DsMenu), findsNothing);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find
                .ancestor(
                  of: find.byWidgetPredicate(
                    (w) =>
                        w is Focus &&
                        w.focusNode == FocusManager.instance.primaryFocus,
                  ),
                  matching: find.byType(DsIconButton),
                )
                .evaluate()
                .isNotEmpty ||
            focused?.findAncestorWidgetOfExactType<DsIconButton>() != null,
        isTrue,
      );
      expect(shown, 0);
    });
  });

  group('panels', () {
    testWidgets('an Alert sheet with actions honours showClose', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        const SizedBox(
          width: 440,
          child: DsBottomSheet<void>(
            type: DsBottomSheetType.alert,
            title: _title,
            showClose: true,
            primaryAction: DsOverlayAction(label: 'OK'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
    });
  });
}
