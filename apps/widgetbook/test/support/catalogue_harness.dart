import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Opens the catalogue at [initialRoute] on a 1600 × 1000 view.
Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
  tester.view.physicalSize = const Size(1600, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// The first widget of type [T].
T first<T extends Widget>(WidgetTester tester) =>
    tester.widget<T>(find.byType(T).first);

/// The checks every catalogue folder shares: its [components] are the
/// [declared] families, which map to [families] (the widget each use case
/// shows, or [useCaseTypes] for `Family/UseCase`), and every use case
/// renders that widget once in an [ActionStage] at its [path].
void folderTests({
  required List<WidgetbookComponent> Function() components,
  required List<String> declared,
  required Map<String, Type> families,
  required String Function(String component, String useCase) path,
  Map<String, Type> useCaseTypes = const {},
}) {
  test('the folder lists its families', () {
    expect(components().map((component) => component.name), families.keys);
    expect(declared, families.keys);
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');
        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(
            useCaseTypes['${component.name}/${useCase.name}'] ??
                families[component.name] ??
                Widget,
          ),
          findsOneWidget,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
