import 'package:design_system/design_system.dart';
import 'package:design_system/src/foundation/illustrations/internal/ds_svg_color_mapper.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_illustration.dart';

void main() {
  useFakeIllustration();

  final boundaryKey = GlobalKey();

  Future<void> pumpIllustration(
    WidgetTester tester,
    Widget illustration, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? DsTheme.light(),
        home: Center(
          child: RepaintBoundary(key: boundaryKey, child: illustration),
        ),
      ),
    );
  }

  /// Waits until the asset is decoded and painted.
  Future<void> settle(WidgetTester tester) async {
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    await tester.runAsync(
      () => (picture.bytesLoader as SvgAssetLoader).loadBytes(null),
    );
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
  }

  /// The distinct opaque RGB colours of the pumped illustration.
  Future<Set<int>> paintedColors(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data;
    });
    if (bytes == null) fail('the illustration was not rasterized');
    return {
      for (var i = 0; i < bytes.lengthInBytes; i += 4)
        if (bytes.getUint8(i + 3) == 0xFF) bytes.getUint32(i) >> 8,
    };
  }

  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  test('the colour mapper swaps a mapped colour and keeps the alpha', () {
    const mapper = DsSvgColorMapper({fakeInk: Color(0xFF00FF00)});
    expect(
      mapper.substitute(null, 'path', 'stroke', const Color(fakeInk)),
      const Color(0xFF00FF00),
    );
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0x801D1D1D)),
      const Color(0xFF00FF00).withValues(alpha: 0x80 / 0xFF),
    );
    // A colour that is not mapped stays as exported.
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(fakeUnmapped)),
      const Color(fakeUnmapped),
    );
    expect(mapper, const DsSvgColorMapper({fakeInk: Color(0xFF00FF00)}));
    expect(
      mapper.hashCode,
      const DsSvgColorMapper({fakeInk: Color(0xFF00FF00)}).hashCode,
    );
    expect(
      mapper,
      isNot(const DsSvgColorMapper({fakeInk: Color(0xFF0000FF)})),
    );
  });

  testWidgets('paints the art of the caller at 240 x 180', (tester) async {
    await pumpIllustration(tester, const DsIllustration(memoryIllustration));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DsIllustration)),
      const Size(240, 180),
    );
    expect(await paintedColors(tester), isNotEmpty);
    final loader =
        tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
            as SvgAssetLoader;
    expect(loader.assetName, fakeAssetPath);
  });

  testWidgets('a custom width keeps the 4 : 3 ratio', (tester) async {
    await pumpIllustration(
      tester,
      const DsIllustration(memoryIllustration, width: 160),
    );
    expect(
      tester.getSize(find.byType(DsIllustration)),
      const Size(160, 120),
    );
  });

  for (final (name, theme) in [
    ('light', DsTheme.light()),
    ('dark', DsTheme.dark()),
  ]) {
    testWidgets('colours follow the $name theme', (tester) async {
      await pumpIllustration(
        tester,
        const DsIllustration(memoryIllustration),
        theme: theme,
      );
      await settle(tester);

      final scheme = theme.colorScheme;
      final colors = await paintedColors(tester);
      expect(colors, contains(rgb(scheme.onSurface)));
      expect(colors, contains(rgb(scheme.tertiaryContainer)));
      // A colour the art does not map stays as exported.
      expect(colors, contains(fakeUnmapped & 0xFFFFFF));
      if (theme.brightness == Brightness.dark) {
        expect(colors, isNot(contains(0x1D1D1D)));
        expect(colors, isNot(contains(0xFFB84D)));
      }
    });
  }

  test('the width must be finite and positive', () {
    for (final width in [0.0, -1.0, double.infinity]) {
      expect(
        () => DsIllustration(memoryIllustration, width: width),
        throwsAssertionError,
        reason: '$width',
      );
    }
  });

  testWidgets('decorative unless labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIllustration(
      tester,
      const DsIllustration(memoryIllustration, semanticLabel: ''),
    );
    expect(
      find.descendant(
        of: find.byType(DsIllustration),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && (widget.properties.image ?? false),
        ),
      ),
      findsNothing,
    );

    await pumpIllustration(
      tester,
      const DsIllustration(
        memoryIllustration,
        semanticLabel: 'Нет соединения',
      ),
    );
    expect(find.bySemanticsLabel('Нет соединения'), findsOneWidget);
    handle.dispose();
  });
}
