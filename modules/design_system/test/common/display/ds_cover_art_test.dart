import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_illustration.dart';
import '../actions/support/action_harness.dart';

void main() {
  useFakeIllustration();

  Future<void> pumpArt(
    WidgetTester tester, {
    Size? size = const Size(440, 200),
  }) => tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      home: Align(
        alignment: Alignment.topLeft,
        child: size == null
            ? const UnconstrainedBox(child: DsCoverArt(fakeIllustration))
            : SizedBox.fromSize(
                size: size,
                child: const DsCoverArt(fakeIllustration),
              ),
      ),
    ),
  );

  testWidgets('fills its box on Surface Container, decorative', (tester) async {
    await pumpArt(tester);
    expect(tester.getSize(find.byType(DsCoverArt)), const Size(440, 200));
    final fill = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(DsCoverArt),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(fill.color, DsTheme.light().colorScheme.surfaceContainer);
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture.fit, BoxFit.cover);
    expect(picture.alignment, Alignment.bottomCenter);
    expect(picture.excludeFromSemantics, isTrue);
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.assetName, fakeAssetPath);
  });

  testWidgets('unbounded constraints take the Figma frame size', (
    tester,
  ) async {
    await pumpArt(tester, size: null);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DsCoverArt)), DsSize.coverArt);
  });

  testWidgets('DsPressable: custom shape and padding', (tester) async {
    var taps = 0;
    await pumpAction(
      tester,
      DsPressable(
        onPressed: () => taps++,
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
        child: const SizedBox.square(dimension: 88),
      ),
    );
    final frame = frameOf(tester);
    expect(frame.shape, const CircleBorder());
    expect(frame.padding, EdgeInsets.zero);
    expect(visualSize(tester), const Size(88, 88));
    await tester.tap(find.byType(DsPressable));
    expect(taps, 1);
  });
}
