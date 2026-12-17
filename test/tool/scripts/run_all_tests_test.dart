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
    root = Directory.systemTemp.createTempSync('run_all_tests_');
    copyPaths(workspace, root, ['tool/scripts/run_all_tests.sh']);
    log = File('${root.path}/calls.log')..createSync();

    // Stand-ins for flutter and dart: record the call and its directory.
    final bin = Directory('${root.path}/bin')..createSync();
    for (final name in ['flutter', 'dart']) {
      File('${bin.path}/$name').writeAsStringSync(
        '#!/usr/bin/env bash\n'
        'echo "$name \$* @\${PWD##*/}" >> "\$CALL_LOG"\n'
        'exit "\${FAKE_EXIT:-0}"\n',
      );
      Process.runSync('chmod', ['+x', '${bin.path}/$name']);
    }

    for (final package in [
      'apps/client_app',
      'modules/core',
      'config/brand',
      'packages/tools',
    ]) {
      Directory('${root.path}/$package/test').createSync(recursive: true);
      File('${root.path}/$package/pubspec.yaml').writeAsStringSync('name: x\n');
    }
    // No test folder: skipped.
    Directory('${root.path}/modules/no_tests').createSync(recursive: true);
    File('${root.path}/modules/no_tests/pubspec.yaml').writeAsStringSync(
      'name: y\n',
    );
    copyPaths(workspace, root, [
      'config/brand/brand.production.json',
      'test/fixtures/brand/brand.ci.json',
    ]);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<ProcessResult> run({Map<String, String> environment = const {}}) =>
      Process.run(
        'bash',
        ['${root.path}/tool/scripts/run_all_tests.sh'],
        environment: {
          'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
          'CALL_LOG': log.path,
          ...environment,
        },
      );

  test('runs flutter test per package with the production brand', () async {
    final result = await run();

    expect(result.exitCode, 0, reason: '${result.stderr}');
    final calls = log.readAsLinesSync();
    const brand = '--dart-define-from-file=config/brand/brand.production.json';
    expect(
      calls,
      contains(
        'flutter test apps/client_app $brand @${root.uri.pathSegments[root.uri.pathSegments.length - 2]}',
      ),
    );
    expect(
      calls
          .where((c) => c.startsWith('flutter test '))
          .map((c) => c.split(' ')[2]),
      [
        'apps/client_app',
        'modules/core',
        'config/brand',
      ],
    );
    expect(
      calls.where((c) => c.startsWith('flutter test ')),
      everyElement(contains(brand)),
    );
    expect(result.stdout, contains('Running 4 test suites'));
    expect(result.stdout, contains('All test suites passed.'));
  });

  test('runs a Dart package with pub get and dart test', () async {
    await run();

    final calls = log.readAsLinesSync();
    expect(calls, contains('dart pub get @tools'));
    expect(calls, contains('dart test @tools'));
    expect(
      calls.where((c) => c.startsWith('dart ')).any((c) => c.contains('brand')),
      isFalse,
    );
  });

  test('BRAND_FILE picks another brand file', () async {
    await run(environment: {'BRAND_FILE': 'test/fixtures/brand/brand.ci.json'});

    expect(
      log.readAsLinesSync().where((c) => c.startsWith('flutter test ')),
      everyElement(
        contains('--dart-define-from-file=test/fixtures/brand/brand.ci.json'),
      ),
    );
  });

  test(
    'fails before running anything when the brand file is missing',
    () async {
      final result = await run(environment: {'BRAND_FILE': 'nope.json'});

      expect(result.exitCode, 1);
      expect(result.stderr, contains('Brand file not found: nope.json'));
      expect(log.readAsStringSync(), isEmpty);
    },
  );

  test('stops at the first failing suite', () async {
    final result = await run(environment: {'FAKE_EXIT': '1'});

    expect(result.exitCode, isNot(0));
    expect(log.readAsLinesSync(), hasLength(1));
    expect(result.stdout, isNot(contains('All test suites passed.')));
  });

  test('reports when no suite exists', () async {
    for (final package in ['apps', 'modules', 'config', 'packages']) {
      Directory('${root.path}/$package').deleteSync(recursive: true);
    }
    copyPaths(workspace, root, ['config/brand/brand.production.json']);

    final result = await run();

    expect(result.exitCode, 0);
    expect(result.stdout, contains('No test suites found.'));
  });
}
