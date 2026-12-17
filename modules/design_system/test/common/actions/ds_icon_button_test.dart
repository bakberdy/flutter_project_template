import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  testWidgets('every type and tone is a fixed 48 × 48 with a 24 glyph', (
    tester,
  ) async {
    for (final type in DsButtonType.values) {
      for (final tone in DsActionTone.values) {
        await pumpAction(
          tester,
          DsIconButton(
            icon: DsIcons.add,
            semanticLabel: 'Добавить',
            onPressed: noop,
            type: type,
            tone: tone,
          ),
          layout: (child) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child],
          ),
        );
        final reason = '$type $tone';
        expect(visualSize(tester), const Size.square(48), reason: reason);
        expect(
          tester.getSize(find.byType(DsIcon)),
          const Size.square(24),
          reason: reason,
        );
        final box = tester.getRect(find.byType(DsIconButton).last);
        expect(
          tester.getCenter(find.byType(DsIcon)),
          tester.getCenter(actionFrame),
          reason: reason,
        );
        expect(box.width, 440, reason: reason);
      }
    }
  });

  testWidgets('the accessible name is announced instead of the glyph', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAction(
      tester,
      DsIconButton(
        icon: DsIcons.trash,
        semanticLabel: 'Удалить',
        onPressed: noop,
        type: DsButtonType.text,
        tone: DsActionTone.destructive,
      ),
    );
    expect(
      tester.getSemantics(semanticsOf(DsIconButton)),
      isSemantics(isButton: true, isEnabled: true, label: 'Удалить'),
    );
    expect(frameOf(tester).style.content, schemeOf(tester).error);
    semantics.dispose();
  });

  test('an empty accessible name is rejected', () {
    expect(
      () => DsIconButton(
        icon: DsIcons.add,
        semanticLabel: '',
        onPressed: noop,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('loading shows the spinner in place of the glyph', (
    tester,
  ) async {
    var taps = 0;
    await pumpAction(
      tester,
      DsIconButton(
        icon: DsIcons.add,
        semanticLabel: 'Добавить',
        onPressed: () => taps++,
        loading: true,
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(visualSize(tester), const Size.square(48));
    await tester.tap(find.byType(DsIconButton));
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('Outlined draws the Outline stroke of Button/Outlined', (
    tester,
  ) async {
    await pumpAction(
      tester,
      DsIconButton(
        icon: DsIcons.add,
        semanticLabel: 'Добавить',
        onPressed: noop,
        type: DsButtonType.outlined,
      ),
    );
    expect(frameOf(tester).style.border?.color, schemeOf(tester).outline);
  });
}
