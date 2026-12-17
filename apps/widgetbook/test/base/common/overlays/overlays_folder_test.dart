import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/overlays/desktop_overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/mobile/overlays/mobile_overlays_folder.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(
    WidgetTester tester,
    String initialRoute, {
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    // Images decode outside the fake clock: let them, then rebuild.
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Durations.short4));
      await tester.pump();
    }
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // A Loading image never finishes: its progress never settles.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
  }

  /// Decodes the sample photo once, so the viewer use cases show it from
  /// the image cache at once.
  Future<void> decodeSamplePhoto(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (built) {
          context = built;
          return const SizedBox.shrink();
        },
      ),
    );
    await tester.runAsync(
      () => precacheImage(DataDisplayKnobs.photo, context),
    );
  }

  List<WidgetbookComponent> components() => [
    ...OverlaysFolder.components(),
  ];

  /// What each family shows inline, or after its launcher is tapped.
  const shown = {
    'Menu': DsMenu,
    'Popover': DsPopover,
    // The catalogue is 1600 wide: the desktop alert.
    'Alert': DsDialog<bool>,
    'ImageViewer': DsImageViewer,
  };

  test('every overlay family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), OverlaysFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Menu'], [
      ...OverlaysFolder.menuVariants.keys,
      'Adaptive',
    ]);
    expect(useCases['Popover'], OverlaysFolder.popoverVariants.keys);
    expect(useCases['Alert'], ['Adaptive']);
    expect(useCases['ImageViewer'], [
      ...OverlaysFolder.viewerVariants.keys,
      'Adaptive',
    ]);
  });

  testWidgets('the Alert use case opens a sheet alert at mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final alert = components()
        .singleWhere((component) => component.name == 'Alert')
        .useCases
        .single;
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        localizationsDelegates:
            DesignSystemLocalizations.localizationsDelegates,
        supportedLocales: DesignSystemLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: alert.builder)),
      ),
    );
    await tester.tap(find.text(OverlaysFolder.open));
    await tester.pumpAndSettle();
    expect(find.byType(DsBottomSheet<bool>), findsOneWidget);
    expect(find.byType(DsDialog<bool>), findsNothing);
  });

  testWidgets('every use case renders and opens its overlay', (tester) async {
    await decodeSamplePhoto(tester);
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = CatalogueTree.route(component.name, useCase.name);
        await pumpCatalogue(
          tester,
          '/?path=$path',
          settle: !useCase.name.contains('Loading'),
        );
        expect(tester.takeException(), isNull, reason: path);

        if (find.byType(OverlayLauncher).evaluate().isNotEmpty) {
          await tester.tap(find.text(OverlaysFolder.open));
          // The drawer's loading progress never settles.
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }
        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(shown[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('overlays open in the theme of the use case, not the app', (
    tester,
  ) async {
    final dark = DsTheme.dark();
    for (final open in <void Function(BuildContext)>[
      (anchor) => DsPopover.show<void>(
        anchor,
        builder: (_) => const Text(OverlaysFolder.text),
      ),
      (anchor) => DsDrawer.show<void>(
        anchor,
        builder: (_) => const DsDrawer<void>(
          title: OverlaysFolder.title,
          child: Text(OverlaysFolder.text),
        ),
      ),
      (anchor) => DsDialog.show<void>(
        anchor,
        builder: (_) => const DsDialog<void>(title: OverlaysFolder.title),
      ),
      (anchor) => DsBottomSheet.show<void>(
        anchor,
        builder: (_) => const DsBottomSheet<void>(title: OverlaysFolder.title),
      ),
      (anchor) => DsMenu.show(
        anchor,
        title: OverlaysFolder.title,
        items: OverlaysFolder.menuItems(),
      ),
      (anchor) => DsAlert.show<void>(
        anchor,
        title: OverlaysFolder.title,
        primaryAction: const DsOverlayAction(
          label: DesktopOverlaysFolder.primary,
        ),
      ),
      (anchor) => DsPermissionDialog.show(
        anchor,
        icon: DsIcons.camera,
        title: OverlaysFolder.title,
        description: OverlaysFolder.text,
        allowLabel: MobileOverlaysFolder.allow,
        notNowLabel: MobileOverlaysFolder.notNow,
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates:
              DesignSystemLocalizations.localizationsDelegates,
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          home: Theme(
            data: dark,
            child: Scaffold(
              body: OverlayLauncher(label: OverlaysFolder.open, onOpen: open),
            ),
          ),
        ),
      );
      await tester.tap(find.text(OverlaysFolder.open));
      await tester.pumpAndSettle();
      final text = find.text(OverlaysFolder.text).evaluate().isNotEmpty
          ? find.text(OverlaysFolder.text)
          : find.text(OverlaysFolder.title);
      expect(
        Theme.of(tester.element(text)).colorScheme.surface,
        dark.colorScheme.surface,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
