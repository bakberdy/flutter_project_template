import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// The test-support packages (`admin_test_support`, `client_test_support`)
/// hold handwritten fakes and are for tests only:
/// - no `lib/` of any app, module or package imports them (a package may
///   import its own sources);
/// - they are listed only under `dev_dependencies`: `admin_test_support` by
///   the admin app and modules, `client_test_support` by the client app and
///   modules.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test('no shipped code imports a test-support package', () {
    expect(libImportViolations(workspace), isEmpty);
  });

  test('test-support packages are dev dependencies of their side only', () {
    expect(pubspecViolations(workspace), isEmpty);
  });
}

const _supportPackages = {
  'admin_test_support': 'admin_',
  'client_test_support': 'client_',
};

/// `lib/` files that import a test-support package of another package.
List<String> libImportViolations(Directory workspace) {
  final violations = <String>[];
  for (final package in _packages(workspace)) {
    final lib = Directory('${package.path}/lib');
    if (!lib.existsSync()) continue;
    final own = _packageName(package);
    for (final file in lib.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final support in _supportPackages.keys) {
        if (support == own) continue;
        if (source.contains('package:$support/')) {
          violations.add(
            '${_relative(workspace, file)} imports package:$support',
          );
        }
      }
    }
  }
  return violations;
}

/// Pubspecs that list a test-support package outside `dev_dependencies` or
/// on the wrong side.
List<String> pubspecViolations(Directory workspace) {
  final violations = <String>[];
  for (final package in _packages(workspace)) {
    final name = _packageName(package);
    final pubspec = loadYaml(
      File('${package.path}/pubspec.yaml').readAsStringSync(),
    ) as YamlMap;
    for (final MapEntry(key: support, value: prefix)
        in _supportPackages.entries) {
      if (name == support) continue;
      for (final section in const ['dependencies', 'dependency_overrides']) {
        final map = pubspec[section];
        if (map is YamlMap && map.containsKey(support)) {
          violations.add('$name lists $support under $section');
        }
      }
      final dev = pubspec['dev_dependencies'];
      if (dev is YamlMap && dev.containsKey(support)) {
        // `admin_app`, `admin_users` ... and `client_app`, `client_auth` ...
        final onItsSide = name.startsWith(prefix);
        if (!onItsSide) {
          violations.add('$name lists $support, which is not its side');
        }
      }
    }
  }
  return violations;
}

Iterable<Directory> _packages(Directory workspace) sync* {
  for (final root in const ['apps', 'modules', 'packages']) {
    final dir = Directory('${workspace.path}/$root');
    if (!dir.existsSync()) continue;
    for (final entry in dir.listSync().whereType<Directory>()) {
      if (File('${entry.path}/pubspec.yaml').existsSync()) yield entry;
    }
  }
}

String _packageName(Directory package) =>
    (loadYaml(File('${package.path}/pubspec.yaml').readAsStringSync())
            as YamlMap)['name']
        as String;

String _relative(Directory workspace, File file) =>
    file.path.substring(workspace.path.length + 1);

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
