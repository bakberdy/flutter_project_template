import 'dart:io';

import 'package:test/test.dart';

import '../support/workspace_fixture.dart';

const _script = 'tool/validation/check_hardcoded_ui_strings.dart';

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('hardcoded_ui_');
    Directory('${root.path}/modules').createSync();
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: workspace\nworkspace:\n  - modules/client_demo\n',
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  void widget(String source, {String name = 'demo_page.dart'}) {
    File(
        '${root.path}/modules/client_demo/lib/src/features/demo/presentation/'
        'widgets/$name',
      )
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(source);
  }

  Future<ProcessResult> run([List<String> arguments = const []]) =>
      runDartScript(workspace, _script, arguments, workingDirectory: root);

  test('passes when UI text comes from localization', () async {
    widget('final label = Text(context.l10n.title);\n');

    final result = await run();

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(result.stdout, contains('No hardcoded UI strings found'));
  });

  test('fails on a literal in Text and names the file and line', () async {
    widget("// header\nfinal label = Text('Hello there');\n");

    final result = await run();

    expect(result.exitCode, 1);
    expect(
      result.stderr,
      allOf(contains('demo_page.dart:2'), contains('Hello there')),
    );
  });

  test('fails on a literal in a labelled argument', () async {
    widget("final button = Button(label: 'Save');\n");

    final result = await run();

    expect(result.exitCode, 1);
    expect(result.stderr, contains('Save'));
  });

  test('an allow comment on the line above skips the literal', () async {
    widget(
      '// hardcoded-ui-text: allow, a code\n'
      "final label = Text('ABC');\n",
    );

    final result = await run();

    expect(result.exitCode, 0, reason: '${result.stderr}');
  });

  test('--non-blocking reports but exits 0', () async {
    widget("final label = Text('Hello');\n");

    final result = await run(['--non-blocking']);

    expect(result.exitCode, 0);
    expect(result.stderr, contains('Hardcoded UI strings found'));
  });

  test('ignores generated and non-UI files', () async {
    widget("final label = Text('Hello');\n", name: 'demo_page.g.dart');
    File('${root.path}/modules/client_demo/lib/src/features/demo/domain/a.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync("final label = Text('Hello');\n");

    final result = await run();

    expect(result.exitCode, 0, reason: '${result.stderr}');
  });

  test('--root narrows the scan; an absolute root is a usage error', () async {
    widget("final label = Text('Hello');\n");

    final scoped = await run(['--root', 'modules/other']);
    final absolute = await run(['--root', '/etc']);

    expect(scoped.exitCode, 0, reason: '${scoped.stderr}');
    expect(absolute.exitCode, 64);
  });

  test('an unknown argument is a usage error', () async {
    final result = await run(['--nope']);

    expect(result.exitCode, 64);
  });
}
