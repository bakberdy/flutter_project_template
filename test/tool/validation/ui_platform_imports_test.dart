import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';

/// The UI layout rules (AGENTS.md, "UI folder layout"):
/// - design_system `foundation/` imports no component folder or barrel;
/// - `design_system.dart` / `shared.dart` export no `mobile` folder, no barrel
///   exports another, and every public `shared` UI file is exported by exactly
///   its matching barrel.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test('the workspace follows the UI import rules', () {
    expect(uiImportViolations(workspace), isEmpty);
  });

  test('the workspace barrels follow the barrel contract', () {
    expect(barrelViolations(workspace), isEmpty);
  });

  group('fixtures', () {
    late Directory fixture;

    setUp(() {
      fixture = Directory.systemTemp.createTempSync('ui_platform_imports_');
    });

    tearDown(() => fixture.deleteSync(recursive: true));

    void write(String path, String source) {
      File('${fixture.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
    }

    final cases = <String, (String, String)>{
      'foundation importing common': (
        'modules/design_system/lib/src/foundation/theme/a.dart',
        "import 'package:design_system/src/common/actions/b.dart';",
      ),
      'foundation importing mobile': (
        'modules/design_system/lib/src/foundation/theme/a.dart',
        "import 'package:design_system/src/mobile/actions/b.dart';",
      ),
      'foundation importing the overall barrel': (
        'modules/design_system/lib/src/foundation/theme/a.dart',
        "import 'package:design_system/design_system.dart';",
      ),
    };

    for (final MapEntry(key: name, value: (path, source)) in cases.entries) {
      test('reports $name', () {
        write(path, '$source\n');
        expect(uiImportViolations(fixture), [
          '$path -> ${source.split("'")[1]}',
        ]);
      });
    }

    test('allows common importing the mobile folder', () {
      write(
        'modules/design_system/lib/src/common/overlays/a.dart',
        "import 'package:design_system/src/mobile/overlays/b.dart';\n",
      );
      expect(uiImportViolations(fixture), isEmpty);
    });

    test('reports platform exports, barrel re-exports and missing files', () {
      write(
        'modules/design_system/lib/design_system.dart',
        "export 'src/mobile/overlays/a.dart';\nexport 'ui_mobile.dart';\n",
      );
      write('$_sharedMobile/c.dart', '');
      write('$_sharedMobile/internal/d.dart', '');
      const ds = 'modules/design_system/lib/design_system.dart';
      expect(barrelViolations(fixture), [
        '$ds exports src/mobile/overlays/a.dart (a platform folder)',
        '$ds exports ui_mobile.dart (another barrel)',
        '$_sharedMobile/c.dart is exported by [], expected [ui_mobile.dart]',
      ]);
    });
  });
}

const _sharedMobile =
    'modules/shared/lib/src/features/shell/presentation/widgets/mobile';

/// A `shared` widget file: `src/features/(feature)/presentation/widgets/
/// (platform)/…`. Group 1 is the feature, group 2 the platform.
final _sharedWidget = RegExp(
  '^modules/shared/lib/src/features/([^/]+)/presentation/widgets/'
  '(common|mobile)/',
);

/// The barrels of each package.
const _barrels = {
  'design_system': ['design_system.dart', 'ui_mobile.dart'],
  'shared': ['shared.dart', 'ui_mobile.dart'],
};

final _directive = RegExp(
  r'''^\s*(import|export|part)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Workspace-relative paths the files under a folder must not import.
Map<String, List<String>> _forbidden() => {
  'modules/design_system/lib/src/foundation/': [
    'modules/design_system/lib/src/common/',
    'modules/design_system/lib/src/mobile/',
    for (final barrel in _barrels['design_system'] ?? const <String>[])
      'modules/design_system/lib/$barrel',
    'modules/shared/',
  ],
};

/// `<file> -> <uri>` for every import, export or part under [workspace]
/// that breaks the UI import rules.
List<String> uiImportViolations(Directory workspace) {
  final violations = <String>[];
  for (final MapEntry(key: dir, value: forbidden) in _forbidden().entries) {
    for (final file in _dartFiles(Directory('${workspace.path}/$dir'))) {
      final path = _relative(workspace, file);
      for (final match in _directive.allMatches(file.readAsStringSync())) {
        final uri = match.group(2) ?? '';
        final target = _resolve(path, uri);
        if (target != null && forbidden.any(target.startsWith)) {
          violations.add('$path -> $uri');
        }
      }
    }
  }
  return violations..sort();
}

/// Breaks of the barrel contract under [workspace].
List<String> barrelViolations(Directory workspace) {
  final violations = <String>[];
  final exportersOf = <String, List<String>>{};
  for (final MapEntry(key: package, value: barrels) in _barrels.entries) {
    final lib = 'modules/$package/lib/';
    for (final barrel in barrels) {
      final file = File('${workspace.path}/$lib$barrel');
      if (!file.existsSync()) continue;
      final overall = barrel == barrels.first;
      for (final match in _directive.allMatches(file.readAsStringSync())) {
        if (match.group(1) != 'export') continue;
        final uri = match.group(2) ?? '';
        final target = _resolve('$lib$barrel', uri) ?? '';
        final inside = target.substring(
          target.startsWith(lib) ? lib.length : 0,
        );
        if (overall &&
            RegExp(
              '^src/(features/[^/]+/presentation/widgets/)?mobile/',
            ).hasMatch(inside)) {
          violations.add('$lib$barrel exports $uri (a platform folder)');
        }
        if (!inside.contains('/')) {
          violations.add('$lib$barrel exports $uri (another barrel)');
        }
        (exportersOf[target] ??= []).add(barrel);
      }
    }
  }
  const expected = {
    'common': 'shared.dart',
    'mobile': 'ui_mobile.dart',
  };
  final features = Directory(
    '${workspace.path}/modules/shared/lib/src/features',
  );
  for (final file in _dartFiles(features)) {
    final path = _relative(workspace, file);
    final platform = _sharedWidget.firstMatch(path)?.group(2);
    final barrel = expected[platform];
    if (barrel == null || path.contains('/internal/')) continue;
    final exporters = exportersOf[path] ?? const [];
    if (exporters.length != 1 || exporters.single != barrel) {
      violations.add(
        '$path is exported by [${exporters.join(', ')}], '
        'expected [$barrel]',
      );
    }
  }
  return violations..sort();
}

Iterable<File> _dartFiles(Directory dir) => dir.existsSync()
    ? dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
    : const [];

String _relative(Directory workspace, File file) =>
    file.absolute.path.substring(workspace.absolute.path.length + 1);

/// Workspace-relative path of [uri] used in the workspace-relative [from],
/// or `null` for a `dart:` or other non-file URI.
String? _resolve(String from, String uri) {
  final package = RegExp(r'^package:(\w+)/(.*)$').firstMatch(uri);
  if (package != null) {
    return 'modules/${package.group(1)}/lib/${package.group(2)}';
  }
  if (uri.contains(':')) return null;
  return Uri.parse(from).resolve(uri).path;
}

/// The workspace root: the nearest directory above the test's package
/// config whose `pubspec.yaml` declares `workspace:`.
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
      throw StateError('No workspace pubspec above ${config ?? dir.path}');
    }
    dir = parent;
  }
}
