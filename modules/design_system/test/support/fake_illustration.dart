import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

import 'package_assets.dart';

/// The two exported colours of [fakeSvg] and their roles.
const fakeInk = 0xFF1D1D1D;
const fakeAccent = 0xFFFFB84D;

/// A colour the art's role map does not know.
const fakeUnmapped = 0xFF123456;

/// The bundle key of the in-memory test scene ([useFakeIllustration]).
const fakeAssetPath = 'packages/test_scene/scene.svg';

/// A real, declared SVG of the package (an icon) standing in for a scene in
/// the tests that only look at layout: the design system holds no
/// illustration of its own.

/// A 4 : 3 scene with two mapped colours and one unmapped.
const fakeSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="240" height="180" viewBox="0 0 240 180">
<rect width="120" height="180" fill="#1D1D1D"/>
<rect x="120" width="120" height="90" fill="#FFB84D"/>
<rect x="120" y="90" width="120" height="90" fill="#123456"/>
</svg>''';

/// A test double for the art a module supplies: the design system holds
/// no scene of its own.
class FakeIllustration implements DsIllustrationArt {
  const FakeIllustration([this.assetPath = fakeAssetPath]);

  @override
  final String assetPath;

  @override
  Map<int, Color> colorsOf(BuildContext context) {
    final scheme = context.dsColors;
    return {fakeInk: scheme.onSurface, fakeAccent: scheme.tertiaryContainer};
  }
}

const fakeIllustration = FakeIllustration();

/// The in-memory scene: serve it with [useFakeIllustration].
const memoryIllustration = fakeIllustration;

/// Package assets plus [fakeSvg] under [fakeAssetPath].
void useFakeIllustration() =>
    usePackageAssets(inMemory: {fakeAssetPath: fakeSvg});
