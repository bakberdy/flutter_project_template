import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// The `brand` package (`config/brand`) is readable from `shared`, the feature
/// modules and the apps, and never from `core` or `design_system`:
/// - `architecture.yaml` has the `brand` group and module, the module allows
///   no group, and `core`, `design_system` and `admin_api` do not allow the
///   group while `shared` and every feature module do;
/// - no pubspec of `core` or `design_system` depends on `brand`;
/// - the root pubspec lists `config/brand` in the workspace.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test('architecture.yaml declares the brand group and module', () {
    final architecture = _yaml(workspace, 'architecture.yaml');
    final groups = architecture['groups'] as YamlMap;
    expect((groups['brand'] as YamlList).toList(), ['brand']);
    final brand = (architecture['modules'] as YamlMap)['brand'] as YamlMap;
    expect(brand['path'], 'config/brand');
    expect((brand['allow'] as YamlMap)['groups'], isEmpty);
  });

  test('only shared and feature modules allow the brand group', () {
    final architecture = _yaml(workspace, 'architecture.yaml');
    final features =
        ((architecture['groups'] as YamlMap)['features'] as YamlList)
            .cast<String>()
            .toSet();
    expect(_modulesAllowing(architecture, 'brand'), {'shared', ...features});
  });

  test('core and design_system do not depend on brand', () {
    for (final package in ['core', 'design_system']) {
      final pubspec = _yaml(workspace, 'modules/$package/pubspec.yaml');
      for (final key in [
        'dependencies',
        'dev_dependencies',
        'dependency_overrides',
      ]) {
        expect(
          (pubspec[key] as YamlMap?)?.containsKey('brand') ?? false,
          isFalse,
          reason: '$package lists brand under $key',
        );
      }
    }
  });

  test('the workspace lists config/brand', () {
    final pubspec = _yaml(workspace, 'pubspec.yaml');
    expect((pubspec['workspace'] as YamlList).contains('config/brand'), isTrue);
  });
}

YamlMap _yaml(Directory workspace, String path) =>
    loadYaml(File('${workspace.path}/$path').readAsStringSync()) as YamlMap;

Set<String> _modulesAllowing(YamlMap architecture, String group) {
  final modules = architecture['modules'] as YamlMap? ?? YamlMap();
  return {
    for (final MapEntry(:key, :value) in modules.entries)
      if ((((value as YamlMap?)?['allow'] as YamlMap?)?['groups'] as YamlList?)
              ?.contains(group) ??
          false)
        key as String,
  };
}

Future<Directory> _workspaceRoot() async {
  final config = await Isolate.packageConfig;
  var dir = config == null
      ? Directory.current.absolute
      : File.fromUri(config).parent;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(
          '^workspace:',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Workspace root not found');
    }
    dir = parent;
  }
}
