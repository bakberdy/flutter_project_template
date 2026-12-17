import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/common/pickers/pickers_folder.dart';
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
    ...PickersFolder.components(),
  ];

  /// What each family shows inline, or after its launcher is tapped.
  const shown = {
    'DatePicker': DsDatePicker,
    'DateRangePicker': DsDateRangePicker,
    'TimePicker': DsTimePicker,
  };

  test('every overlay family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), PickersFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['DatePicker'], ['DatePicker', 'Disabled Days', 'Adaptive']);
    expect(useCases['DateRangePicker'], [
      ...PickersFolder.rangeVariants.keys,
      'Adaptive',
    ]);
    expect(useCases['TimePicker'], [
      'TimePicker',
      'No Quick Times',
      'Adaptive',
    ]);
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
}
