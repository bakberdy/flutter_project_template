import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/generation/src/brand_files.dart';
import '../support/workspace_fixture.dart';

/// The dummy brand of `test/fixtures/brand/` is what the dummy-brand CI job
/// copies over `config/brand/`: it must be complete and hold nothing of the
/// real brand.
void main() {
  late Directory workspace;
  late Directory fixture;

  setUpAll(() async {
    workspace = await workspaceRoot();
    fixture = Directory('${workspace.path}/test/fixtures/brand/config/brand');
  });

  test('is a complete brand for both flavors', () {
    final root = Directory.systemTemp.createTempSync('dummy_brand_');
    addTearDown(() => root.deleteSync(recursive: true));
    for (final entity in fixture.listSync(recursive: true)) {
      if (entity is! File) continue;
      final relative = entity.path.substring(fixture.path.length);
      File('${root.path}/config/brand$relative')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(entity.readAsBytesSync());
    }

    // Validates keys, flavors and that every image path exists.
    final files = loadBrandFiles(root);

    expect(
      files.map((file) => file.flavor),
      unorderedEquals([
        'development',
        'production',
      ]),
    );
  });

  test('holds no word or image of the real brand', () {
    final real = (jsonDecode(
      File(
        '${workspace.path}/config/brand/brand.production.json',
      ).readAsStringSync(),
    ) as Map<String, Object?>)['BRAND_APP_NAME'].toString();

    for (final entity in fixture.listSync(recursive: true)) {
      if (entity is! File) continue;
      final relative = entity.path.substring(fixture.path.length);
      expect(relative.toLowerCase(), isNot(contains(real.toLowerCase())));
      if (entity.path.endsWith('.json')) {
        expect(
          entity.readAsStringSync().toLowerCase(),
          isNot(contains(real.toLowerCase())),
          reason: entity.path,
        );
      }
      final original = File('${workspace.path}/config/brand$relative');
      if (original.existsSync() && entity.path.endsWith('.png')) {
        expect(
          entity.readAsBytesSync(),
          isNot(original.readAsBytesSync()),
          reason: '$relative must be a neutral image of its own',
        );
      }
    }
  });

  test('the CI flavor brand is the production file of the dummy brand', () {
    final ci = File('${workspace.path}/test/fixtures/brand/brand.ci.json');

    expect(
      jsonDecode(ci.readAsStringSync()),
      jsonDecode(
        File('${fixture.path}/brand.production.json').readAsStringSync(),
      ),
    );
  });
}
