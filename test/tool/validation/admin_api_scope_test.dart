import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// `admin_api` (the generated `/v1/admin` client) is for the Web Admin only:
/// - in `architecture.yaml` only `admin_*` modules allow the `admin_api`
///   group;
/// - no pubspec under `apps/` except `admin_app`, and none under `modules/`
///   except the `admin_*` modules, depends on `admin_api`.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test('only admin modules allow the admin_api group', () {
    expect(architectureViolations(workspace), isEmpty);
  });

  test('only admin packages depend on admin_api', () {
    expect(pubspecViolations(workspace), isEmpty);
  });

  test(
    'admin_analytics, admin_auth, admin_compliance, admin_events, '
    '''
admin_moderation, admin_places, admin_users and admin_app 
may use admin_api''',
    () {
      final architecture = _architecture(workspace);
      expect(_modulesAllowing(architecture, 'admin_api'), {
        'admin_analytics',
        'admin_auth',
        'admin_compliance',
        'admin_events',
        'admin_moderation',
        'admin_places',
        'admin_users',
      });
      expect(
        _dependsOnAdminApi(
          File('${workspace.path}/apps/admin_app/pubspec.yaml'),
        ),
        isTrue,
      );
    },
  );

  group('fixtures', () {
    late Directory fixture;

    setUp(() {
      fixture = Directory.systemTemp.createTempSync('admin_api_scope_');
    });

    tearDown(() => fixture.deleteSync(recursive: true));

    void write(String path, String source) {
      File('${fixture.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
    }

    test('reports a non-admin module allowing the admin_api group', () {
      write('architecture.yaml', '''
groups:
  admin_api: [admin_api]
modules:
  admin_auth:
    path: modules/admin_auth
    allow:
      groups: [core, admin_api]
  client_auth:
    path: modules/client_auth
    allow:
      groups: [core, admin_api]
''');
      expect(architectureViolations(fixture), ['client_auth']);
    });

    for (final path in [
      'apps/client_app/pubspec.yaml',
      'apps/widgetbook/pubspec.yaml',
      'modules/client_auth/pubspec.yaml',
      'modules/core/pubspec.yaml',
      'modules/shared/pubspec.yaml',
      'modules/design_system/pubspec.yaml',
    ]) {
      test('reports $path depending on admin_api', () {
        write(path, '''
name: x
dependencies:
  admin_api:
    path: ../../modules/admin_api
''');
        expect(pubspecViolations(fixture), [path]);
      });
    }

    test('reports a dev dependency as well', () {
      write('modules/shared/pubspec.yaml', '''
name: shared
dev_dependencies:
  admin_api: ^0.1.0
''');
      expect(pubspecViolations(fixture), ['modules/shared/pubspec.yaml']);
    });

    test('accepts admin_app and admin modules', () {
      for (final path in [
        'apps/admin_app/pubspec.yaml',
        'modules/admin_auth/pubspec.yaml',
        'modules/admin_users/pubspec.yaml',
      ]) {
        write(path, '''
name: x
dependencies:
  admin_api: ^0.1.0
''');
      }
      expect(pubspecViolations(fixture), isEmpty);
    });
  });
}

/// Modules that allow the `admin_api` group but are not `admin_*` modules.
List<String> architectureViolations(Directory workspace) => _modulesAllowing(
  _architecture(workspace),
  'admin_api',
).where((name) => !name.startsWith('admin_')).toList()..sort();

/// Workspace-relative pubspec paths that depend on `admin_api` outside
/// `apps/admin_app` and the `admin_*` modules.
List<String> pubspecViolations(Directory workspace) {
  final violations = <String>[];
  for (final root in ['apps', 'modules']) {
    final dir = Directory('${workspace.path}/$root');
    if (!dir.existsSync()) continue;
    for (final package in dir.listSync().whereType<Directory>()) {
      final name = package.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final pubspec = File('${package.path}/pubspec.yaml');
      if (!pubspec.existsSync() || !_dependsOnAdminApi(pubspec)) continue;
      final allowed = root == 'apps'
          ? name == 'admin_app'
          : name.startsWith('admin_') && name != 'admin_api';
      if (!allowed) violations.add('$root/$name/pubspec.yaml');
    }
  }
  return violations..sort();
}

bool _dependsOnAdminApi(File pubspec) {
  final yaml = loadYaml(pubspec.readAsStringSync());
  if (yaml is! YamlMap) return false;
  return [
    'dependencies',
    'dev_dependencies',
    'dependency_overrides',
  ].any((key) => (yaml[key] as YamlMap?)?.containsKey('admin_api') ?? false);
}

YamlMap _architecture(Directory workspace) =>
    loadYaml(File('${workspace.path}/architecture.yaml').readAsStringSync())
        as YamlMap;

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
