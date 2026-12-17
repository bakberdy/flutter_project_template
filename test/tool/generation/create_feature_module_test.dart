import 'dart:io';

import 'package:test/test.dart';

import '../support/workspace_fixture.dart';

const _script = 'tool/generation/create_feature_module.dart';

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('create_feature_module_');
    Directory('${root.path}/modules').createSync();
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: workspace\n'
      'workspace:\n'
      '  - modules/core\n'
      '  - modules/shared\n'
      '\n'
      'dev_dependencies:\n'
      '  test: ^1.0.0\n',
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<ProcessResult> run(List<String> arguments) =>
      runDartScript(workspace, _script, ['--root', root.path, ...arguments]);

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  test('scaffolds the module and registers it in the workspace', () async {
    final result = await run(['client_orders', '--no-codegen']);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    for (final path in [
      'modules/client_orders/pubspec.yaml',
      'modules/client_orders/build.yaml',
      'modules/client_orders/l10n.yaml',
      'modules/client_orders/README.md',
      'modules/client_orders/lib/l10n/client_orders_en.arb',
      'modules/client_orders/lib/l10n/client_orders_ru.arb',
      'modules/client_orders/lib/l10n/client_orders_kk.arb',
    ]) {
      expect(File('${root.path}/$path').existsSync(), isTrue, reason: path);
    }
    expect(
      read('modules/client_orders/pubspec.yaml'),
      contains('name: client_orders'),
    );
    expect(
      Directory(
        '${root.path}/modules/client_orders/lib/src/features/client_orders/domain',
      ).existsSync(),
      isTrue,
    );
    expect(
      read('pubspec.yaml'),
      contains('  - modules/shared\n  - modules/client_orders\n'),
    );
    expect(result.stdout, contains('Code generation skipped'));
  });

  test('uses --feature for the feature folder', () async {
    final result = await run([
      'admin_reports',
      '--feature',
      'reports',
      '--no-codegen',
    ]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      Directory('${root.path}/modules/admin_reports/lib/src/features/reports')
          .existsSync(),
      isTrue,
    );
  });

  test('refuses a module that already exists', () async {
    Directory('${root.path}/modules/client_orders').createSync();

    final result = await run(['client_orders', '--no-codegen']);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('Module already exists'));
  });

  test('refuses a name that is not lower snake_case', () async {
    final result = await run(['ClientOrders', '--no-codegen']);

    expect(result.exitCode, 64);
    expect(result.stderr, contains('lower snake_case'));
  });

  test('requires a module name', () async {
    final result = await run(['--no-codegen']);

    expect(result.exitCode, 64);
    expect(result.stderr, contains('module_name is required'));
  });

  test('refuses a root without a workspace pubspec', () async {
    File('${root.path}/pubspec.yaml').writeAsStringSync('name: single\n');

    final result = await run(['client_orders', '--no-codegen']);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('does not define a workspace'));
  });

  test('--help prints the usage', () async {
    final result = await run(['--help']);

    expect(result.exitCode, 0);
    expect(result.stdout, contains('create_feature_module.dart <module_name>'));
  });
}
