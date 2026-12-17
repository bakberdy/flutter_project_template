import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/validation/check_design_tokens.dart';

const _designAccessors =
    'modules/design_system/lib/src/foundation/extensions/'
    'build_context_ds_x.dart';
const _designTheme =
    'modules/design_system/lib/src/foundation/theme/theme.dart';
const _designPalette =
    'modules/design_system/lib/src/foundation/tokens/palette.dart';
const _sharedAccessors =
    'modules/shared/lib/src/extensions/build_context_ds_x.dart';

void main() {
  late Directory workspace;

  setUp(() {
    workspace = Directory.systemTemp.createTempSync('check_design_tokens_');
  });

  tearDown(() {
    if (workspace.existsSync()) workspace.deleteSync(recursive: true);
  });

  void write(String path, String source) {
    File('${workspace.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(source);
  }

  /// Root pubspec listing [packages] (`path` or `path:dep1,dep2`), each with
  /// its own pubspec whose `dependencies` name the other packages.
  void members(List<String> packages) {
    final paths = [for (final entry in packages) entry.split(':').first];
    write(
      'pubspec.yaml',
      'name: ws\nworkspace:\n${paths.map((path) => '  - $path\n').join()}',
    );
    Directory('${workspace.path}/modules').createSync(recursive: true);
    for (final entry in packages) {
      final [path, ...rest] = entry.split(':');
      final dependencies = rest.isEmpty || rest.first.isEmpty
          ? <String>[]
          : rest.first.split(',');
      write(
        '$path/pubspec.yaml',
        'name: ${path.split('/').last}\n'
            'dependencies:\n  flutter:\n    sdk: flutter\n'
            '${dependencies.map((name) => '  $name: any\n').join()}'
            'dev_dependencies:\n  dev_only: any\n',
      );
    }
  }

  int run(StringBuffer out, StringBuffer err, {List<String>? roots}) =>
      runDesignTokenCheck(workspace, roots: roots, out: out, err: err);

  List<String> violations(List<String> roots) => scanDesignTokens(
    workspace,
    roots,
  ).violations.map((violation) => violation.toString()).toList();

  int cli(
    List<String> arguments,
    StringBuffer out,
    StringBuffer err, {
    Directory? current,
  }) => runDesignTokenCli(
    arguments,
    current: current ?? workspace,
    out: out,
    err: err,
  );

  group('rules', () {
    setUp(() => members(['modules/feature']));

    test('reports workspace path, line and pattern and exits with 1', () {
      write(
        'modules/feature/lib/src/widgets/bad.dart',
        'final a = Color(0xFF000000);\n'
            'final b = Colors.red;\n'
            'final c = Theme.of(context);\n'
            'final d = ColorScheme.fromSeed(seedColor: a);\n'
            'final e = Color(0XFF000000);\n'
            'final f = Color(4278190080);\n'
            'final g = Color.fromARGB(255, 0, 0, 0);\n'
            'final h = Theme.maybeOf(context);\n'
            'final i = DesignSpacingTokens.md + DesignRadiusTokens.md;\n'
            'final j = context.designColors;\n'
            'final k = context.designTextTheme;\n'
            'final l = Icon(Icons.add);\n'
            'final m = DsIcon(DsIcons.add);\n',
      );
      final out = StringBuffer();
      final err = StringBuffer();

      expect(run(out, err), 1);
      const file = 'modules/feature/lib/src/widgets/bad.dart';
      expect(violations(['modules/feature']), [
        '$file:1: Color(literal',
        '$file:2: Colors.',
        '$file:3: Theme.of(',
        '$file:4: fromSeed',
        '$file:5: Color(literal',
        '$file:6: Color(literal',
        '$file:7: Color.from',
        '$file:8: Theme.maybeOf(',
        '$file:9: retired design-system name',
        '$file:10: retired design-system name',
        '$file:11: retired design-system name',
        '$file:12: Icons.',
      ]);
      expect(err.toString(), contains('$file:1: Color(literal'));
    });

    test('ignores comments, keeps strings and honours the marker', () {
      write(
        'modules/feature/lib/a.dart',
        '/// Never call Theme.of(context) here.\n'
            'final a = 1; // Colors.red in a trailing comment\n'
            '/* Colors.red\n'
            '   Theme.of(context) */ final b = 2;\n'
            "final c = 'http://x'; final d = Colors.red;\n"
            '// Debug-only swatch. design-tokens: allow\n'
            'final e = Colors.red;\n'
            'final f = Colors.blue; // design-tokens: allow\n'
            'final g = Colors.green;\n',
      );

      expect(violations(['modules/feature']), [
        'modules/feature/lib/a.dart:5: Colors.',
        'modules/feature/lib/a.dart:9: Colors.',
      ]);
    });

    test('skips generated files', () {
      for (final path in [
        'gen/assets.gen.dart',
        'gen/l10n/feature_localizations_ru.dart',
        'src/a.g.dart',
        'src/a.gr.dart',
        'src/a.gen.dart',
        'src/a.freezed.dart',
        'src/a.config.dart',
        'src/a.mocks.dart',
      ]) {
        write('modules/feature/lib/$path', 'final a = Colors.red;\n');
      }
      write('modules/feature/lib/src/ok.dart', 'final a = 1;\n');

      expect(violations(['modules/feature']), isEmpty);
      expect(scanDesignTokens(workspace, ['modules/feature']).files, 1);
    });
  });

  test('scans every workspace package with a lib/', () {
    members(['apps/client', 'modules/core', 'modules/no_lib']);
    write('apps/client/lib/main.dart', 'final a = Colors.red;\n');
    write('modules/core/lib/core.dart', 'final a = Theme.of(context);\n');
    write('modules/no_lib/test/a_test.dart', 'final a = Colors.red;\n');
    write('modules/stray/lib/stray.dart', 'final a = Colors.red;\n');
    write('tool/script.dart', 'final a = Colors.red;\n');

    expect(defaultDesignTokenRoots(workspace), ['apps/client', 'modules/core']);
    final err = StringBuffer();
    expect(run(StringBuffer(), err), 1);
    expect(
      err.toString(),
      allOf(
        contains('apps/client/lib/main.dart:1: Colors.'),
        contains('modules/core/lib/core.dart:1: Theme.of('),
        isNot(contains('no_lib')),
        isNot(contains('stray')),
        isNot(contains('tool/script.dart')),
      ),
    );
  });

  test('allows literals in design system token and theme files', () {
    members(['modules/design_system']);
    write(
      _designPalette,
      'const a = Color(0xFF000000);\nfinal b = Color.fromARGB(1, 2, 3, 4);\n',
    );
    write(
      _designTheme,
      'final a = Colors.transparent;\nfinal b = Theme.of(context);\n'
      'final c = Theme.maybeOf(context);\n',
    );
    write(_designAccessors, 'final a = Theme.of(context).colorScheme;\n');
    final out = StringBuffer();
    final err = StringBuffer();

    expect(run(out, err), 0);
    expect(err.toString(), isEmpty);
    expect(out.toString(), contains('No design token violations found'));
  });

  test('the allow-list does not apply to another package', () {
    members(['modules/shared']);
    write('modules/shared/lib/src/tokens/a.dart', 'const a = Color(0xFF0);\n');
    write('modules/shared/lib/src/theme/b.dart', 'final b = Colors.red;\n');
    write(_sharedAccessors, 'final c = Theme.of(context);\n');

    expect(
      violations(['modules/shared']),
      unorderedEquals([
        'modules/shared/lib/src/tokens/a.dart:1: Color(literal',
        'modules/shared/lib/src/theme/b.dart:1: Colors.',
        '$_sharedAccessors:1: Theme.of(',
      ]),
    );
  });

  test('rejects hex outside tokens and fromSeed everywhere', () {
    members(['modules/design_system']);
    write(
      _designTheme,
      'const a = Color(0xFF000000);\n',
    );
    write(
      _designPalette,
      'final s = ColorScheme.fromSeed();\n',
    );
    write(_designAccessors, 'final a = Colors.red;\n');

    expect(
      violations(['modules/design_system']),
      unorderedEquals([
        '$_designTheme:1: Color(literal',
        '$_designPalette:1: fromSeed',
        '$_designAccessors:1: Colors.',
      ]),
    );
  });

  group('roots', () {
    test('normalises, de-duplicates and rejects bad paths', () {
      expect(normalizeWorkspacePath('./apps/admin/'), 'apps/admin');
      expect(normalizeWorkspacePath(r'apps\admin'), 'apps/admin');
      expect(
        parseDesignTokenArguments([
          '--root',
          'apps/admin',
          '--root',
          './apps/admin/',
        ]).roots,
        ['apps/admin'],
      );
      expect(parseDesignTokenArguments([]).isEmpty, isTrue);
      for (final bad in ['.', './', '', '..', 'apps/..', 'apps/../x', '/abs']) {
        expect(
          () => normalizeWorkspacePath(bad),
          throwsFormatException,
          reason: bad,
        );
      }
      expect(() => parseDesignTokenArguments(['--all']), throwsFormatException);
      expect(
        () => parseDesignTokenArguments(['--root']),
        throwsFormatException,
      );
    });

    test('--root narrows the scan and rejects non-workspace packages', () {
      members(['apps/admin', 'apps/client']);
      write('apps/admin/lib/main.dart', 'final a = Colors.red;\n');
      write('apps/client/lib/main.dart', 'final a = Colors.red;\n');
      write('modules/stray/lib/a.dart', 'final a = 1;\n');

      final err = StringBuffer();
      expect(cli(['--root', './apps/admin'], StringBuffer(), err), 1);
      expect(err.toString(), contains('apps/admin/lib/main.dart:1'));
      expect(err.toString(), isNot(contains('apps/client')));

      final stray = StringBuffer();
      expect(cli(['--root', 'modules/stray'], StringBuffer(), stray), 2);
      expect(stray.toString(), contains('Not a workspace package'));
    });

    test('--dependencies-of follows workspace dependencies', () {
      members([
        'apps/admin:feature',
        'modules/feature:core',
        'modules/core',
        'modules/client_only',
        'modules/dev_only',
      ]);
      for (final path in [
        'apps/admin',
        'modules/feature',
        'modules/core',
        'modules/client_only',
        'modules/dev_only',
      ]) {
        write('$path/lib/a.dart', 'final a = 1;\n');
      }

      expect(workspaceDependencyClosure(workspace, 'apps/admin'), [
        'apps/admin',
        'modules/core',
        'modules/feature',
      ]);
      final out = StringBuffer();
      expect(cli(['--dependencies-of', 'apps/admin'], out, StringBuffer()), 0);
      expect(out.toString(), contains('in 3 packages'));
      final err = StringBuffer();
      expect(
        cli(['--dependencies-of', 'modules/stray'], StringBuffer(), err),
        2,
      );
      expect(err.toString(), contains('Not a workspace package'));
    });

    test('exits with 2 when a root has no lib/ or nothing is scanned', () {
      members(['apps/admin', 'modules/empty', 'modules/no_lib']);
      write('apps/admin/lib/main.dart', 'final a = 1;\n');
      Directory('${workspace.path}/modules/empty/lib').createSync();
      final err = StringBuffer();

      expect(run(StringBuffer(), err, roots: ['modules/no_lib']), 2);
      expect(err.toString(), contains('modules/no_lib/lib'));

      final empty = StringBuffer();
      expect(run(StringBuffer(), empty, roots: ['modules/empty']), 2);
      expect(empty.toString(), contains('Nothing to scan'));
      expect(run(StringBuffer(), StringBuffer(), roots: []), 2);
    });
  });

  group('workspace root', () {
    test('is found from a nested directory', () {
      members(['apps/admin']);
      write('apps/admin/lib/main.dart', 'final a = 1;\n');
      final nested = Directory('${workspace.path}/apps/admin/lib')
        ..createSync(recursive: true);

      expect(
        findWorkspaceRoot(nested)?.path,
        workspace.absolute.path,
      );
      final out = StringBuffer();
      expect(cli([], out, StringBuffer(), current: nested), 0);
      expect(out.toString(), contains('1 files in 1 packages'));
    });

    test('a package pubspec without workspace: is not a root', () {
      write('pubspec.yaml', 'name: plain\n');
      Directory('${workspace.path}/modules').createSync();

      expect(findWorkspaceRoot(workspace), isNull);
      final err = StringBuffer();
      expect(cli([], StringBuffer(), err), 2);
      expect(err.toString(), contains('Could not find the workspace root'));
    });

    test('a bad argument exits with 2 and prints the usage', () {
      final err = StringBuffer();
      expect(cli(['--all'], StringBuffer(), err), 2);
      expect(
        err.toString(),
        allOf(contains('Unknown argument: --all'), contains('Usage:')),
      );
    });
  });

  test('main() exits with 2 and the usage on a bad argument', () async {
    final result = await Process.run(Platform.resolvedExecutable, [
      'run',
      'tool/validation/check_design_tokens.dart',
      '--root',
      '..',
    ]);

    expect(result.exitCode, 2);
    expect(result.stderr, contains('Usage:'));
  });

  test('the workspace is clean', () {
    // `dart test` runs from the workspace root.
    final root = findWorkspaceRoot(Directory.current);
    if (root == null) fail('run the tool tests from the workspace');

    final out = StringBuffer();
    final err = StringBuffer();
    expect(
      runDesignTokenCheck(root, out: out, err: err),
      0,
      reason: err.toString(),
    );
  });
}
