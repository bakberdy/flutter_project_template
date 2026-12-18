import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/generation/src/outputs.dart';
import '../../../tool/generation/src/palette.dart';
import '../support/workspace_fixture.dart';

const _output =
    'modules/design_system/lib/src/foundation/tokens/ds_palette.g.dart';

Map<String, Object?> _object(Object? value) =>
    value is Map<String, Object?> ? value : throw StateError('not an object');

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('palette_');
    copyPaths(workspace, root, ['config/design/Light.tokens.json']);
    copyPaths(workspace, root, ['config/design/Dark.tokens.json']);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Map<String, Object?> readTokens(String mode) => jsonDecode(
    File('${root.path}/config/design/$mode.tokens.json').readAsStringSync(),
  ) as Map<String, Object?>;

  void writeTokens(String mode, Map<String, Object?> tokens) => File(
    '${root.path}/config/design/$mode.tokens.json',
  ).writeAsStringSync(jsonEncode(tokens));

  Map<String, Object?> schemes(Map<String, Object?> tokens) =>
      _object(tokens['Schemes']);

  Map<String, Object?> value(Map<String, Object?> tokens, String name) =>
      _object(_object(schemes(tokens)[name])[r'$value']);

  /// The Dart literal the export holds for the colour [name] of [mode].
  String literal(String mode, String name) {
    final hex = '${value(readTokens(mode), name)['hex']}';
    return 'Color(0xFF${hex.substring(1).toUpperCase()})';
  }

  String generate() {
    final outputs = paletteOutputs(root, const []);
    expect(outputs, hasLength(1));
    expect(outputs.single.path, _output);
    return (outputs.single as TextOutput).content;
  }

  /// The failure message of the generator.
  Matcher failsWith(Matcher message) => throwsA(
    isA<ConfigException>().having((e) => e.message, 'message', message),
  );

  test('the committed file is what the committed export generates', () {
    final committed = File('${workspace.path}/$_output').readAsStringSync();
    final outputs = paletteOutputs(workspace, const []);

    expect((outputs.single as TextOutput).content, committed);
  });

  test('writes 51 colors per mode under a generated header', () {
    final content = generate();

    expect(content, startsWith('// GENERATED CODE - DO NOT MODIFY BY HAND'));
    expect(content, contains("part of 'ds_palette.dart';"));
    final light = content.substring(
      content.indexOf('const _lightPalette'),
      content.indexOf('const _darkPalette'),
    );
    final dark = content.substring(content.indexOf('const _darkPalette'));
    expect(RegExp(r'Color\(0x').allMatches(light), hasLength(51));
    expect(RegExp(r'Color\(0x').allMatches(dark), hasLength(51));
    expect(light, contains('  primary: ${literal('Light', 'Primary')},'));
    expect(
      light,
      contains(
        '  onPrimaryContainer: ${literal('Light', 'On Primary Container')},',
      ),
    );
    expect(light, contains('  brand: ${literal('Light', 'Brand')},'));
    expect(dark, contains('  brand: ${literal('Dark', 'Brand')},'));
    expect(dark, contains('  onBrand: ${literal('Dark', 'On Brand')},'));
  });

  test('turns the components of a token into the literal', () {
    final tokens = readTokens('Light');
    value(tokens, 'Primary')['components'] = [1, 0.5, 0];
    writeTokens('Light', tokens);

    expect(generate(), contains('  primary: Color(0xFFFF8000),'));
  });

  test('respects the alpha of a token', () {
    final tokens = readTokens('Dark');
    value(tokens, 'Scrim')['alpha'] = 0.5;
    writeTokens('Dark', tokens);

    expect(generate(), contains('  scrim: Color(0x80000000),'));
  });

  test('ignores State Layers, Extended Colors, Add-ons and metadata', () {
    final before = generate();
    final tokens = readTokens('Light');
    _object(tokens['State Layers']).remove('Primary');
    _object(tokens['Extended Colors'])['Surprise'] = 7;
    tokens.remove('Add-ons');
    tokens[r'$extensions'] = {'other': true};
    writeTokens('Light', tokens);

    expect(generate(), before);
  });

  group('fails with a message that names the problem', () {
    test('a missing variable', () {
      final tokens = readTokens('Dark');
      schemes(tokens).remove('On Surface Variant');
      writeTokens('Dark', tokens);

      expect(
        generate,
        failsWith(
          allOf(
            contains('Dark.tokens.json'),
            contains('missing: On Surface Variant'),
          ),
        ),
      );
    });

    test('a renamed variable (missing and unexpected)', () {
      final tokens = readTokens('Light');
      schemes(tokens)['Brand Color'] = schemes(tokens).remove('Brand');
      writeTokens('Light', tokens);

      expect(
        generate,
        failsWith(
          allOf(
            contains('Light.tokens.json'),
            contains('missing: Brand'),
            contains('unexpected: Brand Color'),
          ),
        ),
      );
    });

    test('an extra variable', () {
      final tokens = readTokens('Light');
      schemes(tokens)['Accent'] = schemes(tokens)['Primary'];
      writeTokens('Light', tokens);

      expect(generate, failsWith(contains('unexpected: Accent')));
    });

    test('an unknown group', () {
      final tokens = readTokens('Light');
      tokens['Gradients'] = <String, Object?>{};
      writeTokens('Light', tokens);

      expect(
        generate,
        failsWith(
          allOf(contains('Unknown group "Gradients"'), contains('Light.tok')),
        ),
      );
    });

    test('a missing Schemes group', () {
      final tokens = readTokens('Dark')..remove('Schemes');
      writeTokens('Dark', tokens);

      expect(generate, failsWith(contains('no "Schemes" group')));
    });

    test('a missing file', () {
      File('${root.path}/config/design/Dark.tokens.json').deleteSync();

      expect(generate, failsWith(contains('Missing file')));
    });

    test('a file that is not JSON', () {
      File('${root.path}/config/design/Light.tokens.json')
          .writeAsStringSync('{nope');

      expect(generate, failsWith(contains('not valid JSON')));
    });

    test('an alias instead of a color', () {
      final tokens = readTokens('Light');
      _object(schemes(tokens)['Error'])[r'$value'] = '{Palette.Red}';
      writeTokens('Light', tokens);

      expect(
        generate,
        failsWith(allOf(contains('Schemes/Error'), contains('alias'))),
      );
    });

    test('a color space other than srgb', () {
      final tokens = readTokens('Light');
      value(tokens, 'Error')['colorSpace'] = 'display-p3';
      writeTokens('Light', tokens);

      expect(
        generate,
        failsWith(allOf(contains('Schemes/Error'), contains('display-p3'))),
      );
    });

    test('components out of range or the wrong count', () {
      final tokens = readTokens('Light');
      value(tokens, 'Shadow')['components'] = [0, 2, 0];
      writeTokens('Light', tokens);
      expect(generate, failsWith(contains('Schemes/Shadow')));

      value(tokens, 'Shadow')['components'] = [0, 0];
      writeTokens('Light', tokens);
      expect(generate, failsWith(contains('three numbers')));
    });

    test('an alpha out of range', () {
      final tokens = readTokens('Dark');
      value(tokens, 'Scrim')['alpha'] = 'half';
      writeTokens('Dark', tokens);

      expect(
        generate,
        failsWith(allOf(contains('Schemes/Scrim'), contains('alpha'))),
      );
    });

    test('a token that is not a color', () {
      final tokens = readTokens('Dark');
      _object(schemes(tokens)['Primary'])[r'$type'] = 'number';
      writeTokens('Dark', tokens);

      expect(generate, failsWith(contains(r'$type is not "color"')));
    });
  });
}
