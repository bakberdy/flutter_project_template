import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// Every feature folder (`lib/src/features/<feature>/`) of `shared` and of
/// each feature module is listed under its module's `features` in
/// `architecture.yaml`, and every listed feature has a folder. A module keeps
/// no folder beside `common` and `features` in `lib/src/`. The dependencies
/// of a feature name other listed features of its module and form no loop.
///
/// A feature of `shared` imports no other feature of `shared`: it declares
/// `[]`. That test is off while `main` still has `guest_access` depending on
/// `main_navigation`; the work package that removes the last such dependency
/// sets [_enforceSharedFeatureIndependence] to true. Run it before then with
/// `ENFORCE_SHARED_FEATURE_INDEPENDENCE=1 dart test test/tool/validation/
/// architecture_features_test.dart`.
const _enforceSharedFeatureIndependence = false;

void main() {
  late Directory workspace;
  late YamlMap modules;
  late List<String> checkedModules;

  setUpAll(() async {
    workspace = await _workspaceRoot();
    final architecture = loadYaml(
      File('${workspace.path}/architecture.yaml').readAsStringSync(),
    ) as YamlMap;
    modules = architecture['modules'] as YamlMap;
    final features =
        ((architecture['groups'] as YamlMap)['features'] as YamlList)
            .cast<String>();
    checkedModules = ['shared', ...features];
  });

  test('each feature folder is listed in architecture.yaml', () {
    for (final name in checkedModules) {
      final module = modules[name] as YamlMap;
      final listed = ((module['features'] as YamlMap?)?.keys ?? const [])
          .cast<String>()
          .toSet();
      final folders = _directories(
        Directory('${workspace.path}/${module['path']}/lib/src/features'),
      );
      expect(listed, folders, reason: '$name: features in architecture.yaml');
    }
  });

  test('feature dependencies are listed features and form no loop', () {
    for (final name in checkedModules) {
      final features = (modules[name] as YamlMap)['features'] as YamlMap?;
      if (features == null) continue;
      final graph = {
        for (final entry in features.entries)
          entry.key as String: ((entry.value as YamlList?) ?? YamlList())
              .cast<String>()
              .toList(),
      };
      for (final MapEntry(key: feature, value: dependencies) in graph.entries) {
        for (final dependency in dependencies) {
          expect(
            graph.containsKey(dependency) && dependency != feature,
            isTrue,
            reason: '$name.$feature depends on "$dependency"',
          );
        }
      }
      expect(_loop(graph), isNull, reason: '$name: a loop between features');
    }
  });

  test(
    'every feature of shared declares no dependency',
    () {
      final features = (modules['shared'] as YamlMap)['features'] as YamlMap;
      final dependent = {
        for (final entry in features.entries)
          if (((entry.value as YamlList?) ?? YamlList()).isNotEmpty)
            entry.key as String: (entry.value as YamlList).toList(),
      };
      expect(
        dependent,
        isEmpty,
        reason:
            'shared features import no other shared feature; what several '
            'need lives in shared/lib/src/common',
      );
    },
    skip:
        _enforceSharedFeatureIndependence ||
            Platform.environment['ENFORCE_SHARED_FEATURE_INDEPENDENCE'] == '1'
        ? false
        : 'Off until no shared feature depends on another (WP3).',
  );

  test('lib/src holds only common and features', () {
    for (final name in checkedModules) {
      final module = modules[name] as YamlMap;
      final folders = _directories(
        Directory('${workspace.path}/${module['path']}/lib/src'),
      );
      expect(
        folders.difference({'common', 'features'}),
        isEmpty,
        reason: '$name: folders beside common and features',
      );
    }
  });
}

List<String>? _loop(Map<String, List<String>> graph) {
  final done = <String>{};
  final path = <String>[];
  List<String>? visit(String feature) {
    final index = path.indexOf(feature);
    if (index != -1) return [...path.sublist(index), feature];
    if (!done.add(feature)) return null;
    path.add(feature);
    for (final dependency in graph[feature] ?? const <String>[]) {
      final loop = visit(dependency);
      if (loop != null) return loop;
    }
    path.removeLast();
    return null;
  }

  for (final feature in graph.keys) {
    final loop = visit(feature);
    if (loop != null) return loop;
  }
  return null;
}

Set<String> _directories(Directory directory) => directory.existsSync()
    ? directory
          .listSync()
          .whereType<Directory>()
          .map((entry) => entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty))
          .toSet()
    : const {};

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
      throw StateError('No workspace root above ${Directory.current.path}');
    }
    dir = parent;
  }
}
