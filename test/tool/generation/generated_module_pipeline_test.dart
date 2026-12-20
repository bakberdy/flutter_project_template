import 'dart:io';

import 'package:test/test.dart';

import '../support/workspace_fixture.dart';

/// A module made by `create_feature_module.dart`, with its generators run,
/// passes every check of the repository without a change: formatting, the
/// analyzer with the architecture lints, the validators and its own tests.
///
/// The module is made in a copy of the packages it depends on, so the real
/// workspace stays untouched.
void main() {
  late Directory workspace;
  late Directory copy;

  setUpAll(() async {
    workspace = await workspaceRoot();
    copy = Directory.systemTemp.createTempSync('generated_module_');
    _copyTracked(workspace, copy, const [
      '.gitignore',
      'analysis_options.yaml',
      'architecture.yaml',
      'config/brand',
      'config/design',
      'config/env',
      'modules/core',
      'modules/design_system',
      'modules/shared',
      'packages/project_lints',
      'tool',
    ]);
    File('${copy.path}/pubspec.yaml').writeAsStringSync(
      File('${workspace.path}/pubspec.yaml').readAsStringSync().replaceFirst(
        RegExp(r'^workspace:\n(?:  - .*\n)*', multiLine: true),
        'workspace:\n'
        '  - config/brand\n'
        '  - modules/core\n'
        '  - modules/design_system\n'
        '  - modules/shared\n',
      ),
    );
    await _run(copy, 'git', ['init', '--quiet']);
  });

  tearDownAll(() => copy.deleteSync(recursive: true));

  test(
    'a generated module passes the format, analyze, validator and test checks',
    () async {
      await _run(copy, 'dart', [
        'run',
        'tool/generation/create_feature_module.dart',
        'client_probe',
        '--feature',
        'items',
      ]);
      final module = Directory('${copy.path}/modules/client_probe');

      expect(
        File(
          '${module.path}/lib/src/features/items/data/datasources/'
          'items_data_source.dart',
        ).readAsStringSync(),
        contains('abstract interface class ItemsDataSource'),
      );

      await _run(copy, 'dart', [
        'pub',
        'get',
        '--directory',
        'packages/project_lints',
      ]);
      await _run(module, 'dart', ['format', '--set-exit-if-changed', '.']);
      await _run(copy, 'dart', ['analyze', 'modules/client_probe']);
      await _run(module, 'flutter', ['test']);
      for (final validator in const [
        'check_arb_completeness',
        'check_hardcoded_ui_strings',
        'check_design_tokens',
      ]) {
        await _run(copy, 'dart', ['run', 'tool/validation/$validator.dart']);
      }
      await _run(copy, 'git', ['add', '--all']);
      await _run(copy, 'dart', [
        'run',
        'tool/validation/check_brand.dart',
        '--brand-file',
        '${workspace.path}/config/brand/brand.production.json',
      ]);
    },
    timeout: const Timeout(Duration(minutes: 12)),
  );
}

void _copyTracked(Directory source, Directory target, List<String> paths) {
  final listed = Process.runSync('git', [
    'ls-files',
    '-z',
    '--',
    ...paths,
  ], workingDirectory: source.path);
  expect(listed.exitCode, 0, reason: '${listed.stderr}');
  for (final path in (listed.stdout as String).split('\u0000')) {
    if (path.isEmpty || !File('${source.path}/$path').existsSync()) continue;
    File('${source.path}/$path').copySync(
      (File('${target.path}/$path')..parent.createSync(recursive: true)).path,
    );
  }
}

Future<void> _run(
  Directory directory,
  String executable,
  List<String> arguments,
) async {
  // `dart` and `flutter` come from the PATH; with only fvm they run through it.
  final throughFvm =
      (executable == 'dart' || executable == 'flutter') && !_onPath(executable);
  final process = await Process.start(
    throughFvm ? 'fvm' : executable,
    [if (throughFvm) executable, ...arguments],
    workingDirectory: directory.path,
  );
  final output = StringBuffer();
  process.stdout.transform(const SystemEncoding().decoder).listen(output.write);
  process.stderr.transform(const SystemEncoding().decoder).listen(output.write);
  final code = await process.exitCode;
  expect(
    code,
    0,
    reason: '$executable ${arguments.join(' ')} in ${directory.path}\n$output',
  );
}

bool _onPath(String executable) =>
    Process.runSync(Platform.isWindows ? 'where' : 'which', [
      executable,
    ]).exitCode ==
    0;
