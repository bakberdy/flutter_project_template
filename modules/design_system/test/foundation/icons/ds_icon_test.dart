import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

import '../../support/package_assets.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

void main() {
  usePackageAssets();

  final boundaryKey = GlobalKey();

  Future<void> pumpIcon(
    WidgetTester tester,
    Widget icon, {
    IconThemeData? iconTheme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        home: Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: iconTheme == null
                ? icon
                : IconTheme(data: iconTheme, child: icon),
          ),
        ),
      ),
    );
  }

  /// Waits until the asset of the pumped icon is decoded and laid out.
  Future<void> settleIcon(WidgetTester tester, DsIcons icon) async {
    await tester.runAsync(
      () => SvgAssetLoader(
        icon.assetPath,
        packageName: DsIcons.package,
      ).loadBytes(null),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  /// The distinct opaque colors and the number of painted pixels of the
  /// pumped icon.
  Future<(Set<int>, int)> paintedColors(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data;
    });
    final colors = <int>{};
    var painted = 0;
    if (bytes == null) fail('the icon was not rasterized');
    for (var i = 0; i < bytes.lengthInBytes; i += 4) {
      final alpha = bytes.getUint8(i + 3);
      if (alpha == 0) continue;
      painted++;
      if (alpha == 0xFF) colors.add(bytes.getUint32(i) >> 8);
    }
    return (colors, painted);
  }

  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  ColorFilter? filterOf(WidgetTester tester) =>
      tester.widget<SvgPicture>(find.byType(SvgPicture)).colorFilter;

  for (final icon in DsIcons.values) {
    testWidgets('${icon.name} loads from the bundle and paints 24 x 24', (
      tester,
    ) async {
      // Throws when the asset is missing or is not parsable SVG.
      final bytes = await tester.runAsync(
        () => SvgAssetLoader(
          icon.assetPath,
          packageName: DsIcons.package,
        ).loadBytes(null),
      );
      expect(bytes?.lengthInBytes, greaterThan(0));

      await pumpIcon(
        tester,
        DsIcon(icon),
        iconTheme: const IconThemeData(
          color: _red,
        ),
      );
      await settleIcon(tester, icon);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsIcon)), const Size(24, 24));
      final (colors, painted) = await paintedColors(tester);
      expect(painted, greaterThan(0), reason: 'nothing painted');
      expect(colors, {rgb(_red)}, reason: 'the file color must not show');
    });
  }

  testWidgets('color comes from the parent IconTheme', (tester) async {
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.feedFilled),
      iconTheme: const IconThemeData(color: _blue),
    );

    expect(filterOf(tester), const ColorFilter.mode(_blue, BlendMode.srcIn));
  });

  testWidgets('the IconTheme opacity is applied to its color', (tester) async {
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.add),
      iconTheme: const IconThemeData(color: _blue, opacity: 0.5),
    );

    expect(
      filterOf(tester),
      ColorFilter.mode(_blue.withValues(alpha: 0.5), BlendMode.srcIn),
    );
  });

  testWidgets('explicit color and size override the IconTheme', (tester) async {
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.bell, color: _red, size: 32),
      iconTheme: const IconThemeData(color: _blue, size: 40),
    );
    await settleIcon(tester, DsIcons.bell);

    expect(tester.getSize(find.byType(DsIcon)), const Size(32, 32));
    expect(filterOf(tester), const ColorFilter.mode(_red, BlendMode.srcIn));
    final (colors, _) = await paintedColors(tester);
    expect(colors, {rgb(_red)});
  });

  testWidgets('size comes from the parent IconTheme', (tester) async {
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.add),
      iconTheme: const IconThemeData(size: 40),
    );

    expect(tester.getSize(find.byType(DsIcon)), const Size(40, 40));
  });

  testWidgets('under a plain DsTheme the glyph is on-surface at 24 dp', (
    tester,
  ) async {
    final onSurface = [
      (Brightness.light, expectedLightColor('onSurface')),
      (Brightness.dark, expectedDarkColor('onSurface')),
    ];
    for (final (brightness, color) in onSurface) {
      await tester.pumpWidget(
        MaterialApp(
          theme: brightness == Brightness.light
              ? DsTheme.light()
              : DsTheme.dark(),
          home: const Center(child: DsIcon(DsIcons.search)),
        ),
      );
      // The theme change is animated.
      await tester.pumpAndSettle();

      expect(filterOf(tester), ColorFilter.mode(color, BlendMode.srcIn));
      expect(tester.getSize(find.byType(DsIcon)), const Size(24, 24));
    }
  });

  testWidgets('the IconTheme opacity is applied to an explicit color', (
    tester,
  ) async {
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.add, color: _red),
      iconTheme: const IconThemeData(color: _blue, opacity: 0.38),
    );

    expect(
      filterOf(tester),
      ColorFilter.mode(_red.withValues(alpha: 0.38), BlendMode.srcIn),
    );
  });

  testWidgets('a semantic label makes a labelled image', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.close, semanticLabel: 'Close'),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Close')),
      matchesSemantics(label: 'Close', isImage: true),
    );
    handle.dispose();
  });

  testWidgets('without a label the icon is excluded from semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpIcon(tester, const DsIcon(DsIcons.close));

    expect(
      find.descendant(
        of: find.byType(DsIcon),
        matching: find.byType(Semantics),
      ),
      findsNothing,
    );
    handle.dispose();
  });

  testWidgets('an empty label is excluded from semantics as well', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpIcon(
      tester,
      const DsIcon(DsIcons.close, semanticLabel: ''),
    );

    expect(
      find.descendant(
        of: find.byType(DsIcon),
        matching: find.byType(Semantics),
      ),
      findsNothing,
    );
    handle.dispose();
  });
}
