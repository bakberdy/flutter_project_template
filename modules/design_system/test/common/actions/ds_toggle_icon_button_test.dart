import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  testWidgets('a tap reports the opposite state and swaps the glyph', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var selected = false;
    Future<void> pump() => pumpAction(
      tester,
      DsToggleIconButton(
        selected: selected,
        unselectedIcon: DsIcons.bookmark,
        selectedIcon: DsIcons.bookmarkFilled,
        semanticLabel: 'В закладки',
        onChanged: (value) => selected = value,
      ),
    );

    await pump();
    expect(
      tester.widget<DsIcon>(find.byType(DsIcon)).icon,
      DsIcons.bookmark,
    );
    expect(frameOf(tester).style.content, schemeOf(tester).onSurfaceVariant);
    expect(
      tester.getSemantics(semanticsOf(DsToggleIconButton)),
      isSemantics(
        label: 'В закладки',
        hasToggledState: true,
        isToggled: false,
      ),
    );

    await tester.tap(find.byType(DsToggleIconButton));
    expect(selected, isTrue);
    await pump();
    expect(
      tester.widget<DsIcon>(find.byType(DsIcon)).icon,
      DsIcons.bookmarkFilled,
    );
    expect(frameOf(tester).style.content, schemeOf(tester).primary);
    expect(
      tester.getSemantics(semanticsOf(DsToggleIconButton)),
      isSemantics(hasToggledState: true, isToggled: true),
    );
    expect(visualSize(tester), const Size.square(48));

    await tester.tap(find.byType(DsToggleIconButton));
    expect(selected, isFalse);
    semantics.dispose();
  });

  testWidgets('disabled dims the glyph and ignores taps', (tester) async {
    await pumpAction(
      tester,
      const DsToggleIconButton(
        selected: true,
        unselectedIcon: DsIcons.bookmark,
        selectedIcon: DsIcons.bookmarkFilled,
        semanticLabel: 'В закладки',
        onChanged: null,
      ),
    );
    expect(
      frameOf(tester).style.content,
      schemeOf(tester).onSurface.withValues(alpha: DsState.disabledContent),
    );
  });
}
