import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  testWidgets('Regular is a fixed 56 × 56 with the label as its name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAction(
      tester,
      DsFab(icon: DsIcons.add, label: 'Создать встречу', onPressed: noop),
      width: 1440,
    );
    expect(visualSize(tester), const Size.square(56));
    expect(find.text('Создать встречу'), findsNothing);
    expect(
      tester.getSemantics(semanticsOf(DsFab)),
      isSemantics(isButton: true, label: 'Создать встречу'),
    );
    final style = frameOf(tester).style;
    final scheme = schemeOf(tester);
    expect(style.background, scheme.primary);
    expect(style.content, scheme.onPrimary);
    expect(
      style.shadows,
      tester.element(actionFrame).dsElevations.level3,
    );
    expect(frameOf(tester).shape, DsShape.shapeLarge);
    semantics.dispose();
  });

  testWidgets('Extended hugs its label with 16 · 12 · 20 spacing', (
    tester,
  ) async {
    await pumpAction(
      tester,
      DsFab(
        icon: DsIcons.add,
        label: 'Создать встречу',
        onPressed: noop,
        type: DsFabType.extended,
      ),
      width: 1440,
    );
    final box = tester.getRect(actionFrame);
    final icon = tester.getRect(find.byType(DsIcon));
    final label = tester.getRect(find.text('Создать встречу'));
    expect(box.height, 56);
    expect(icon.left - box.left, 16);
    expect(label.left - icon.right, 12);
    expect(box.right - label.right, 20);
  });

  testWidgets('disabled drops the shadow and dims the content', (
    tester,
  ) async {
    await pumpAction(
      tester,
      const DsFab(
        icon: DsIcons.add,
        label: 'Создать встречу',
        onPressed: null,
        type: DsFabType.extended,
      ),
    );
    final style = frameOf(tester).style;
    expect(style.shadows, isEmpty);
    expect(
      style.background,
      schemeOf(tester).onSurface.withValues(
        alpha: DsState.disabledContainer,
      ),
    );
  });
}
