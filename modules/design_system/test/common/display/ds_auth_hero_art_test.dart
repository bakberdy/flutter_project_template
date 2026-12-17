import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_illustration.dart';

void main() {
  useFakeIllustration();

  for (final (name, theme) in [
    ('light', DsTheme.light()),
    ('dark', DsTheme.dark()),
  ]) {
    testWidgets('paints the art of the caller in the $name theme, decorative', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Center(
            child: SizedBox(
              width: 196,
              child: DsAuthHeroArt(fakeIllustration),
            ),
          ),
        ),
      );
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      final loader = picture.bytesLoader as SvgAssetLoader;
      expect(loader.assetName, fakeAssetPath);
      expect(picture.excludeFromSemantics, isTrue);
      handle.dispose();
    });
  }

  testWidgets('keeps 392 : 340 in a bounded width; unbounded is 392 × 340', (
    tester,
  ) async {
    final art = find.byType(DsAuthHeroArt);
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        home: const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 196,
            child: DsAuthHeroArt(fakeIllustration),
          ),
        ),
      ),
    );
    expect(tester.getSize(art).width, 196);
    expect(tester.getSize(art).height, closeTo(170, 0.01));
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        home: const Align(
          alignment: Alignment.topLeft,
          child: UnconstrainedBox(child: DsAuthHeroArt(fakeIllustration)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(art).width, DsSize.authHero.width);
    expect(tester.getSize(art).height, DsSize.authHero.height);
  });
}
