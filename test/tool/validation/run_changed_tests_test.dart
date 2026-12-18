import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../../../tool/validation/run_changed_tests.dart';

void main() {
  late Directory repository;

  setUp(() {
    repository = Directory.systemTemp.createTempSync(
      'changed_test_packages_',
    );
  });

  tearDown(() {
    if (repository.existsSync()) {
      repository.deleteSync(recursive: true);
    }
  });

  test('runs a package with flutter tests through flutter test', () {
    YamlMap load(String source) => loadYaml(source) as YamlMap;

    expect(
      usesFlutterTest(load('dependencies:\n  flutter:\n    sdk: flutter')),
      isTrue,
    );
    expect(
      usesFlutterTest(
        load('dev_dependencies:\n  flutter_test:\n    sdk: flutter'),
      ),
      isTrue,
    );
    expect(usesFlutterTest(load('dev_dependencies:\n  test: ^1.0.0')), isFalse);
    expect(usesFlutterTest(load('name: plain')), isFalse);
  });

  test('returns each changed testable package once in sorted order', () {
    _createPackage(repository, 'modules/shared');
    _createPackage(repository, 'apps/client_app');
    _createPackage(repository, 'packages/project_lints');

    final result = testPackagePathsForChangedFiles(repository, [
      'modules/shared/lib/shared.dart',
      'apps/client_app/test/app_test.dart',
      'modules/shared/test/shared_test.dart',
      'packages/project_lints/lib/main.dart',
    ]);

    expect(result, [
      'apps/client_app',
      'modules/shared',
      'packages/project_lints',
    ]);
  });

  test('treats config/brand as a testable package', () {
    _createPackage(repository, 'config/brand');
    _createPackage(repository, 'config/other');

    final result = testPackagePathsForChangedFiles(repository, [
      'config/brand/lib/brand_config.dart',
      'config/brand/brand.production.json',
      'config/other/lib/x.dart',
      'config/design/Light.tokens.json',
    ]);

    expect(result, ['config/brand']);
  });

  test('ignores unrelated files and packages without tests', () {
    _createPackage(repository, 'modules/core', withTests: false);

    final result = testPackagePathsForChangedFiles(repository, [
      'README.md',
      'docs/architecture/workspace_structure.md',
      'modules/core/lib/core.dart',
      'tool/validation/run_changed_tests.dart',
    ]);

    expect(result, isEmpty);
  });

  test('adds the workspace root when tool/ or test/ changes', () {
    Directory.fromUri(repository.uri.resolve('test/')).createSync();
    File.fromUri(
      repository.uri.resolve('pubspec.yaml'),
    ).writeAsStringSync('name: workspace\n');

    expect(
      testPackagePathsForChangedFiles(repository, [
        'tool/validation/check_design_tokens.dart',
      ]),
      [rootTestPackage],
    );
    expect(
      testPackagePathsForChangedFiles(repository, [
        'test/tool/validation/check_design_tokens_test.dart',
      ]),
      [rootTestPackage],
    );
    expect(
      testPackagePathsForChangedFiles(repository, ['tool', 'README.md']),
      isEmpty,
    );
  });

  test('adds the workspace root when the module generator base changes', () {
    Directory.fromUri(repository.uri.resolve('test/')).createSync();
    File.fromUri(
      repository.uri.resolve('pubspec.yaml'),
    ).writeAsStringSync('name: workspace\n');
    _createPackage(repository, 'modules/core');
    _createPackage(repository, 'modules/client_x');

    for (final changed in ['architecture.yaml', 'pubspec.yaml', 'Makefile']) {
      expect(
        testPackagePathsForChangedFiles(repository, [changed]),
        [rootTestPackage],
        reason: changed,
      );
    }
    expect(
      testPackagePathsForChangedFiles(repository, ['modules/core/lib/a.dart']),
      [rootTestPackage, 'modules/core'],
    );
    expect(
      testPackagePathsForChangedFiles(repository, [
        'modules/client_x/lib/a.dart',
      ]),
      ['modules/client_x'],
    );
  });

  test('adds the packages with goldens that depend on a changed package', () {
    _createPackage(repository, 'modules/design_system');
    _createPackage(
      repository,
      'modules/shared',
      withGoldens: true,
      dependsOn: ['modules_design_system'],
    );
    // Reaches design_system only through shared.
    _createPackage(
      repository,
      'apps/client_app',
      withGoldens: true,
      dependsOn: ['modules_shared'],
    );
    // Depends on design_system but has no goldens.
    _createPackage(
      repository,
      'modules/client_feed',
      dependsOn: ['modules_design_system'],
    );
    // Has goldens but does not depend on it.
    _createPackage(repository, 'modules/other', withGoldens: true);

    expect(
      testPackagePathsForChangedFiles(repository, [
        'modules/design_system/lib/a.dart',
      ]),
      ['apps/client_app', 'modules/design_system', 'modules/shared'],
    );
    expect(
      testPackagePathsForChangedFiles(repository, [
        'modules/shared/lib/a.dart',
      ]),
      ['apps/client_app', 'modules/shared'],
    );
    expect(
      testPackagePathsForChangedFiles(repository, [
        'apps/client_app/lib/a.dart',
      ]),
      ['apps/client_app'],
    );
  });

  test('adds Widgetbook when design_system or shared changes', () {
    _createPackage(repository, 'apps/widgetbook');
    _createPackage(repository, 'modules/design_system');
    _createPackage(repository, 'modules/shared', withTests: false);
    _createPackage(repository, 'modules/core');

    for (final barrel in ['design_system.dart', 'ui_mobile.dart']) {
      expect(
        testPackagePathsForChangedFiles(repository, [
          'modules/design_system/lib/$barrel',
        ]),
        ['apps/widgetbook', 'modules/design_system'],
        reason: barrel,
      );
    }
    for (final barrel in ['shared.dart', 'ui_mobile.dart']) {
      expect(
        testPackagePathsForChangedFiles(repository, [
          'modules/shared/lib/$barrel',
        ]),
        ['apps/widgetbook'],
        reason: barrel,
      );
    }
    expect(
      testPackagePathsForChangedFiles(repository, [
        'apps/widgetbook/lib/src/catalogue_tree.dart',
      ]),
      ['apps/widgetbook'],
    );
    expect(
      testPackagePathsForChangedFiles(repository, ['modules/core/lib/a.dart']),
      ['modules/core'],
    );
  });
}

void _createPackage(
  Directory repository,
  String path, {
  bool withTests = true,
  bool withGoldens = false,
  List<String> dependsOn = const [],
}) {
  final package = Directory.fromUri(repository.uri.resolve('$path/'))
    ..createSync(recursive: true);
  File.fromUri(package.uri.resolve('pubspec.yaml')).writeAsStringSync(
    'name: ${path.replaceAll('/', '_')}\n'
    '${dependsOn.isEmpty ? '' : 'dependencies:\n'}'
    '${dependsOn.map((name) => '  $name: any\n').join()}',
  );
  if (withGoldens) {
    Directory.fromUri(
      package.uri.resolve('test/ui/goldens/'),
    ).createSync(recursive: true);
  }
  if (withTests) {
    Directory.fromUri(package.uri.resolve('test/')).createSync();
  }
}
