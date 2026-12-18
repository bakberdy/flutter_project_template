import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/package_assets.dart';
import '../../../support/painted_colors.dart';

/// Figma `Type` -> enum value name of the 16 generic scenes, typed by hand
/// from `Shared/Illustration/Status` (read 2026-11-20). `Blocked`, `Deleting`
/// and `Update Required` live in the feature modules that show them.
const _catalog = <String, String>{
  'Success': 'success',
  'Warning': 'warning',
  'Error': 'error',
  'Info': 'info',
  'Pending': 'pending',
  'Offline': 'offline',
  'Server Error': 'serverError',
  'Empty': 'empty',
  'Not Found': 'notFound',
  'Celebrate': 'celebrate',
  'Age Restricted': 'ageRestricted',
  'Invite Invalid': 'inviteInvalid',
  'Rate Limited': 'rateLimited',
  'Location Off': 'locationOff',
  'Camera Off': 'cameraOff',
  'Photos Off': 'photosOff',
};

const _folder = 'assets/illustrations/status';

/// The bundle key without the package prefix.
String _file(StatusIllustration scene) =>
    scene.assetPath.substring('packages/shared/'.length);

void main() {
  usePackageAssets();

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

  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  test('each generic Figma scene is exactly one value, none extra', () {
    expect(_catalog, hasLength(16));
    expect({
      for (final scene in StatusIllustration.values)
        scene.figmaType: scene.name,
    }, _catalog);
  });

  test('the asset folder holds the files of the enum and nothing else', () {
    final files = [
      for (final file in packageDirectory(_folder).listSync())
        if (!file.uri.pathSegments.last.startsWith('.'))
          '$_folder/${file.uri.pathSegments.last}',
    ]..sort();
    expect(
      files,
      [
        for (final scene in StatusIllustration.values) _file(scene),
      ]..sort(),
    );
  });

  test('every colour of every file, in any SVG form, is known', () {
    const props = 'fill|stroke|stop-color|flood-color|lighting-color|color';
    final attribute = RegExp('(?:^|\\s)($props)="([^"]*)"');
    final declaration = RegExp('(?:^|[;"\\s])($props)\\s*:\\s*([^;"]+)');
    final functional = RegExp(r'(?:rgba?|hsla?)\(', caseSensitive: false);
    final hex = RegExp(r'^#[0-9A-F]{6}$');
    for (final scene in StatusIllustration.values) {
      final svg = packageFile(_file(scene)).readAsStringSync();
      expect(functional.hasMatch(svg), isFalse, reason: scene.name);
      final values = [
        for (final match in attribute.allMatches(svg)) match.group(2) ?? '',
        for (final match in declaration.allMatches(svg))
          (match.group(2) ?? '').trim(),
      ];
      expect(values, isNotEmpty, reason: scene.name);
      for (final value in values) {
        if (value == 'none') continue;
        expect(value, matches(hex), reason: '${scene.name}: $value');
        final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
        expect(
          IllustrationColors.roles.containsKey(argb) ||
              IllustrationColors.pinned.containsKey(argb),
          isTrue,
          reason: '${scene.name}: $value is unmapped',
        );
      }
    }
  });

  test('a colour is either a theme role or pinned, never both', () {
    expect(
      IllustrationColors.roles.keys.toSet().intersection(
        IllustrationColors.pinned.keys.toSet(),
      ),
      isEmpty,
    );
  });

  testWidgets('a role colour follows the theme, a pinned one only in dark', (
    tester,
  ) async {
    Future<Map<int, Color>> colorsIn(ThemeData theme) async {
      late Map<int, Color> colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = IllustrationColors.resolve(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return colors;
    }

    final light = DsTheme.light();
    final dark = DsTheme.dark();
    final inLight = await colorsIn(light);
    final inDark = await colorsIn(dark);
    expect(inLight[0xFF1D1D1D], light.colorScheme.onSurface);
    expect(inDark[0xFF1D1D1D], dark.colorScheme.onSurface);
    expect(inLight[0xFF5726D2], light.extension<DsBrandColors>()?.brand);
    // A pinned-palette colour stays in light, takes its DT value in dark.
    expect(inLight.containsKey(0xFFB7F1B9), isFalse);
    expect(inDark[0xFFB7F1B9], const Color(0xFF1D5128));
  });

  for (final scene in StatusIllustration.values) {
    testWidgets('${scene.name} loads from the bundle and paints 240 x 180', (
      tester,
    ) async {
      await pumpIllustration(tester, DsIllustration(scene));
      await settleSvg(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(DsIllustration)),
        const Size(240, 180),
      );
      expect(await paintedColors(tester, boundaryKey), isNotEmpty);
    });
  }

  for (final (name, theme) in [
    ('light', DsTheme.light()),
    ('dark', DsTheme.dark()),
  ]) {
    testWidgets('colours follow the $name theme', (tester) async {
      await pumpIllustration(
        tester,
        const DsIllustration(StatusIllustration.empty),
        theme: theme,
      );
      await settleSvg(tester);

      final scheme = theme.colorScheme;
      final colors = await paintedColors(tester, boundaryKey);
      // Empty: brand benches, tertiary-container lamp, on-surface lines.
      expect(colors, contains(rgb(scheme.onSurface)));
      expect(colors, contains(rgb(scheme.tertiaryContainer)));
      final brand = theme.extension<DsBrandColors>()?.brand;
      expect(brand, isNotNull);
      expect(colors, contains(rgb(brand ?? scheme.primary)));
      if (theme.brightness == Brightness.dark) {
        expect(colors, isNot(contains(0x1D1D1D)));
        expect(colors, isNot(contains(0xFFB84D)));
      }
    });
  }

  // Figma pins these scenes to its Green / Yellow / Blue palettes: fill
  // colours (Primary Container) in LT and DT.
  for (final (scene, light, dark) in [
    (StatusIllustration.success, 0xB7F1B9, 0x1D5128),
    (StatusIllustration.warning, 0xFFD57D, 0x6D5000),
    (StatusIllustration.info, 0xADC3FE, 0x2E4578),
  ]) {
    for (final (name, theme) in [
      ('light', DsTheme.light()),
      ('dark', DsTheme.dark()),
    ]) {
      testWidgets('${scene.name} keeps its Figma palette in $name', (
        tester,
      ) async {
        await pumpIllustration(tester, DsIllustration(scene), theme: theme);
        await settleSvg(tester);

        final colors = await paintedColors(tester, boundaryKey);
        final isDark = theme.brightness == Brightness.dark;
        expect(colors, contains(isDark ? dark : light));
        expect(colors, isNot(contains(isDark ? light : dark)));
        expect(
          colors,
          isNot(contains(rgb(theme.colorScheme.primaryContainer))),
        );
      });
    }
  }
}
