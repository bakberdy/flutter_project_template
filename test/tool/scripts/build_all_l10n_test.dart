import 'dart:io';

import 'package:test/test.dart';

import '../support/workspace_fixture.dart';

void main() {
  late Directory workspace;
  late Directory root;
  late File log;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('build_all_l10n_');
    copyPaths(workspace, root, ['tool/scripts/build_all_l10n.sh']);
    log = File('${root.path}/calls.log')..createSync();
    final bin = Directory('${root.path}/bin')..createSync();
    File('${bin.path}/flutter').writeAsStringSync(
      '#!/usr/bin/env bash\n'
      'echo "flutter \$* @\${PWD##*/}" >> "\$CALL_LOG"\n'
      'exit "\${FAKE_EXIT:-0}"\n',
    );
    Process.runSync('chmod', ['+x', '${bin.path}/flutter']);
  });

  tearDown(() => root.deleteSync(recursive: true));

  void package(String path, {bool l10n = true}) {
    Directory('${root.path}/$path').createSync(recursive: true);
    File('${root.path}/$path/pubspec.yaml').writeAsStringSync('name: x\n');
    if (l10n) File('${root.path}/$path/l10n.yaml').writeAsStringSync('');
  }

  Future<ProcessResult> run({Map<String, String> environment = const {}}) =>
      Process.run(
        'bash',
        ['${root.path}/tool/scripts/build_all_l10n.sh'],
        environment: {
          'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
          'CALL_LOG': log.path,
          ...environment,
        },
      );

  test(
    'runs flutter gen-l10n in every app and module with l10n.yaml',
    () async {
      package('apps/client_app');
      package('modules/core');
      package('modules/design_system', l10n: false);

      final result = await run();

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(log.readAsLinesSync(), [
        'flutter gen-l10n @client_app',
        'flutter gen-l10n @core',
      ]);
      expect(
        result.stdout,
        contains('Generating localizations for 2 packages'),
      );
      expect(result.stdout, contains('generated successfully'));
    },
  );

  test('ignores packages outside apps and modules', () async {
    package('apps/client_app');
    package('packages/tools');
    package('config/brand');

    await run();

    expect(log.readAsLinesSync(), ['flutter gen-l10n @client_app']);
  });

  test('says so when there is nothing to generate', () async {
    package('modules/core', l10n: false);

    final result = await run();

    expect(result.exitCode, 0);
    expect(
      result.stdout,
      contains('No app or module localization configurations found.'),
    );
    expect(log.readAsStringSync(), isEmpty);
  });

  test('stops when a generation fails', () async {
    package('apps/client_app');
    package('modules/core');

    final result = await run(environment: {'FAKE_EXIT': '3'});

    expect(result.exitCode, isNot(0));
    expect(log.readAsLinesSync(), hasLength(1));
  });
}
