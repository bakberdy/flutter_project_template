import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  Widget topCenter(Widget child) =>
      Align(alignment: Alignment.topCenter, child: child);

  testWidgets('with expand false the button hugs its label', (tester) async {
    await pumpAction(
      tester,
      DsButton(label: 'Далее', expand: false, onPressed: () {}),
      width: 440,
      layout: topCenter,
    );
    expect(visualSize(tester).width, lessThan(200));
  });

  testWidgets('by default the button fills the parent width, label centred', (
    tester,
  ) async {
    await pumpAction(
      tester,
      DsButton(label: 'Далее', onPressed: () {}),
      width: 440,
      layout: topCenter,
    );
    expect(tester.takeException(), isNull);
    expect(visualSize(tester).width, 440);
    final label = tester.getCenter(find.text('Далее')).dx;
    expect(label, closeTo(220, 1));
  });

  testWidgets('expand keeps the Figma height and works while loading', (
    tester,
  ) async {
    for (final size in DsButtonSize.values) {
      await pumpAction(
        tester,
        DsButton(
          label: 'Далее',
          size: size,

          loading: true,
          onPressed: () {},
        ),
        width: 320,
        layout: topCenter,
      );
      expect(tester.takeException(), isNull, reason: size.name);
      expect(visualSize(tester), Size(320, size.minHeight), reason: size.name);
    }
  });

  testWidgets('expanded buttons in a Row hug instead of failing', (
    tester,
  ) async {
    await pumpAction(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DsButton(label: 'Назад', onPressed: () {}),
          DsButton(label: 'Далее', onPressed: () {}),
        ],
      ),
      width: 440,
      layout: topCenter,
    );
    expect(tester.takeException(), isNull);
    final first = tester.getSize(find.byType(DsButton).first).width;
    expect(first, lessThan(200));
  });

  testWidgets('an expanded button in Expanded shares the Row width', (
    tester,
  ) async {
    await pumpAction(
      tester,
      Row(
        children: [
          Expanded(
            child: DsButton(label: 'Назад', onPressed: () {}),
          ),
          Expanded(
            child: DsButton(label: 'Далее', onPressed: () {}),
          ),
        ],
      ),
      width: 440,
      layout: topCenter,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DsButton).first).width, 220);
  });
}
