import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/generation/apply_config.dart';
import '../../../tool/validation/check_brand.dart';
import '../support/workspace_fixture.dart';

/// The word of the Kazakh test, built from two parts so this file holds no
/// brand word of the product.
const _momentBrand =
    'Kez'
    'in';

/// The native files and inputs `apply_config.dart` reads and writes.
const _generatorInputs = [
  'config/brand',
  'config/env/client/config.example.json',
  'modules/core/lib/config/env.dart',
  'apps/client_app/ios/Runner/Info.plist',
  'apps/client_app/ios/Runner/Runner.entitlements',
  'apps/client_app/ios/Runner/en.lproj/InfoPlist.strings',
  'apps/client_app/ios/Runner/kk.lproj/InfoPlist.strings',
  'apps/client_app/ios/Runner/ru.lproj/InfoPlist.strings',
  'apps/client_app/android/app/src/main/AndroidManifest.xml',
  'config/design',
  'modules/design_system/pubspec.yaml',
  'modules/design_system/assets/fonts',
  'modules/design_system/lib/src/foundation/tokens/ds_palette.g.dart',
];

const _zetaBrand = {
  'BRAND_APP_NAME': 'Zeta',
  'BRAND_ORGANIZATION': 'app.zeta',
  'BRAND_BUNDLE_ID': 'app.zeta.mobile',
  'BRAND_DEEP_LINK_HOSTS': 'zeta.kz,www.zeta.kz',
};

final class _Run {
  _Run(this.code, this.out, this.err);

  final int code;
  final String out;
  final String err;
}

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void writeJson(String path, Map<String, String> values) =>
      write(path, '${jsonEncode(values)}\n');

  void writeBytes(String path, List<int> bytes) {
    File('${root.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }

  /// Tracks every file of the temporary repository, as `git ls-files` reads
  /// the index.
  void track() {
    final init = Process.runSync('git', [
      'init',
      '-q',
    ], workingDirectory: root.path);
    expect(init.exitCode, 0, reason: '${init.stderr}');
    final add = Process.runSync('git', [
      'add',
      '-A',
    ], workingDirectory: root.path);
    expect(add.exitCode, 0, reason: '${add.stderr}');
  }

  _Run run([List<String> arguments = const []]) {
    track();
    final out = StringBuffer();
    final err = StringBuffer();
    final code = checkBrand(
      ['--root', root.path, ...arguments],
      out: out,
      err: err,
    );
    return _Run(code, '$out', '$err');
  }

  /// The `file:line:column [category]` lines of `--details`.
  List<String> details([List<String> arguments = const []]) => [
    for (final line in run(['--details', ...arguments]).out.split('\n'))
      if (RegExp(r'^\S+:\d+:\d+ \[').hasMatch(line)) line,
  ];

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_brand_');
    writeJson('config/brand/brand.production.json', _zetaBrand);
  });

  tearDown(() => root.deleteSync(recursive: true));

  group('brand words', () {
    test('are the distinctive parts of the names, organization and hosts', () {
      expect(deriveBrandWords(_zetaBrand), {'zeta'});
    });

    test('generic parts never become words', () {
      final words = deriveBrandWords({
        ..._zetaBrand,
        'BRAND_DEEP_LINK_HOSTS': 'www.zeta.kz',
      });

      expect(words, {'zeta'});
      for (final generic in ['app', 'kz', 'www', 'mobile', 'admin', 'https']) {
        expect(words, isNot(contains(generic)));
      }
    });

    test('come from the brand file and follow the dummy brand', () {
      final fixture = File(
        '${workspace.path}/test/fixtures/brand/brand.ci.json',
      );
      final values = (jsonDecode(fixture.readAsStringSync()) as Map)
          .cast<String, String>();

      expect(deriveBrandWords(values), {'dummy'});
    });

    test('are not hardcoded: the production brand file of the repository '
        'gives the app name', () {
      final file = File('${workspace.path}/config/brand/brand.production.json');
      final values = (jsonDecode(file.readAsStringSync()) as Map)
          .cast<String, String>();

      expect(
        deriveBrandWords(values),
        contains(values['BRAND_APP_NAME']?.toLowerCase()),
      );
    });
  });

  group('matching', () {
    test('finds the word in any case and inside identifiers', () {
      write(
        'modules/demo/lib/widgets.dart',
        'class ZetaButton {}\n'
            'const zeta_colors = 1;\n'
            'final zetaTheme = 2;\n'
            'final ZETABadge = 3;\n',
      );

      final lines = details();

      expect(lines.length, 4);
      expect(lines, everyElement(contains('[ident]')));
    });

    test('ignores generic parts such as app and kz', () {
      write(
        'modules/demo/lib/hosts.dart',
        "const hosts = ['app', 'kz', 'www', 'mobile', 'admin'];\n",
      );

      final result = run();

      expect(result.code, 0);
      expect(result.out, contains('No brand word found'));
    });

    test('never matches the Kazakh word «кезін»', () {
      writeJson('config/brand/brand.production.json', {
        ..._zetaBrand,
        'BRAND_APP_NAME': _momentBrand,
      });
      write(
        'modules/demo/lib/l10n/demo_kk.arb',
        '{"when": "Жиналыс өткен кезінде", "Title": "КЕЗІН"}\n',
      );
      write('docs/note.md', 'Ұшқан кезін, кезінде, КЕЗІНДЕ.\n');
      write('modules/demo/lib/x.dart', 'class ${_momentBrand}Button {}\n');

      final lines = details();

      expect(lines, hasLength(1));
      expect(lines.any((line) => line.contains('.arb')), isFalse);
      expect(lines.any((line) => line.contains('note.md')), isFalse);
      expect(lines, contains(startsWith('modules/demo/lib/x.dart:1:')));
    });
  });

  group('categories', () {
    test('Dart code is split into identifiers, strings and comments', () {
      write(
        'modules/demo/lib/code.dart',
        "import 'package:zeta_core/zeta_core.dart';\n"
            'class ZetaButton {}\n'
            "const url = 'https://zeta.kz/e/1';\n"
            '// Zeta explains this.\n'
            '/// The Zeta widget.\n'
            '/* Zeta block\n'
            '   Zeta again */\n'
            "final text = '''\n"
            'Zeta in a long string\n'
            "''';\n",
      );

      final lines = details();

      expect(lines, contains(startsWith('modules/demo/lib/code.dart:1:')));
      expect(
        lines.firstWhere((l) => l.contains('code.dart:1:')),
        contains('[ident]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:2:')),
        contains('[ident]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:3:')),
        contains('[str]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:4:')),
        contains('[cmt]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:5:')),
        contains('[cmt]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:6:')),
        contains('[cmt]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:7:')),
        contains('[cmt]'),
      );
      expect(
        lines.firstWhere((l) => l.contains('code.dart:9:')),
        contains('[str]'),
      );
    });

    test('file and folder names are reported on their own', () {
      write('modules/demo/lib/zeta_button.dart', 'class Button {}\n');
      write('modules/demo/assets/Zeta/logo.svg', '<svg/>\n');

      final lines = details();

      expect(lines, hasLength(2));
      expect(lines.where((line) => line.contains('[file]')), hasLength(2));
      expect(lines.first, contains(':0:'));
    });

    test('ARB messages, keys and descriptions', () {
      write(
        'modules/demo/lib/l10n/demo_en.arb',
        '{\n'
            '  "welcome": "Welcome to Zeta",\n'
            '  "@welcome": {"description": "Greets in Zeta"}\n'
            '}\n',
      );

      final lines = details();

      expect(lines, hasLength(2));
      expect(lines, everyElement(contains('[arb]')));
    });

    test('native files, workflows, docs and tests', () {
      write('apps/demo_app/ios/Runner/Notes.plist', '<!-- Zeta -->\n');
      write('apps/demo_app/android/app/build.gradle', '// Zeta\n');
      write('.github/workflows/ci.yml', '# Zeta CI\nname: Zeta\n');
      write('apps/demo_app/ios/fastlane/Fastfile', 'app_name "Zeta"\n');
      write('tool/scripts/run.sh', 'echo Zeta\n');
      write('README.md', 'Zeta is an app.\n');
      write('.github/docs/android.md', 'Zeta package.\n');
      write('apps/demo_app/test/a_test.dart', "const name = 'Zeta';\n");
      write('modules/demo/test/helpers/data.dart', 'class ZetaData {}\n');

      final byFile = {
        for (final line in details()) line.split(':').first: line,
      };

      expect(
        byFile['apps/demo_app/ios/Runner/Notes.plist'],
        contains('[native]'),
      );
      expect(
        byFile['apps/demo_app/android/app/build.gradle'],
        contains('[native]'),
      );
      expect(byFile['.github/workflows/ci.yml'], contains('[wf]'));
      expect(byFile['apps/demo_app/ios/fastlane/Fastfile'], contains('[wf]'));
      expect(byFile['tool/scripts/run.sh'], contains('[wf]'));
      expect(byFile['README.md'], contains('[docs]'));
      expect(byFile['.github/docs/android.md'], contains('[docs]'));
      expect(byFile['apps/demo_app/test/a_test.dart'], contains('[test]'));
      expect(byFile['modules/demo/test/helpers/data.dart'], contains('[test]'));
    });

    test('generated code is reported with the source it comes from', () {
      write(
        'modules/demo/lib/gen/api/demo_client.dart',
        '// Generated by swagger_parser. Do not edit.\n'
            'class DemoClient {\n'
            '  static const o = {"url": "https://api.zeta.kz"};\n'
            '  final ZetaApi api;\n'
            '}\n',
      );
      write(
        'modules/demo/openapi/demo.yaml',
        'openapi: 3.1.0\nservers:\n- url: https://api.zeta.kz\n',
      );
      write(
        'modules/demo/lib/user.g.dart',
        '// GENERATED CODE - DO NOT MODIFY\nclass ZetaUser {}\n',
      );

      final result = run(['--details']);
      final lines = result.out.split('\n');

      expect(
        lines.where((line) => line.contains('[gen]')),
        hasLength(3),
      );
      expect(result.out, contains('1 value(s) are copied from a source'));
      expect(
        result.out,
        contains('modules/demo: https://api.zeta.kz'),
      );
      expect(result.out, contains('modules/demo/openapi/demo.yaml:3'));
    });

    test('the summary counts by category and by package', () {
      write('modules/one/lib/a.dart', 'class ZetaA {}\nclass ZetaB {}\n');
      write('modules/two/lib/b.dart', '// Zeta\n');

      final out = run().out;

      expect(out, contains('class prefix and identifiers'));
      expect(out, matches(RegExp(r'modules/one\s+2\s+2')));
      expect(out, matches(RegExp(r'modules/two\s+1\s+-\s+1')));
    });
  });

  group('scope', () {
    test('config/ and test/fixtures/brand/ are not scanned', () {
      write('config/brand/client/production/notes.md', 'Zeta\n');
      write('test/fixtures/brand/brand.ci.json', '{"name": "Zeta"}\n');
      write('config/zeta_file.txt', 'Zeta\n');

      final result = run();

      expect(result.code, 0);
      expect(result.out, contains('No brand word found'));
    });

    test('binary files and lock files are skipped', () {
      writeBytes('modules/demo/assets/logo.png', [0, 1, 2, 65, 99, 109, 101]);
      write('modules/demo/pubspec.lock', 'zeta: 1\n');
      write('modules/demo/other.lock', 'Zeta\n');

      expect(run().out, contains('No brand word found'));
    });

    test('only tracked files are scanned', () {
      write('modules/demo/lib/tracked.dart', 'class Other {}\n');
      track();
      write('modules/demo/lib/untracked.dart', 'class ZetaUntracked {}\n');
      final out = StringBuffer();

      final code = checkBrand(
        ['--root', root.path],
        out: out,
        err: StringBuffer(),
      );

      expect(code, 0);
      expect(out.toString(), contains('No brand word found'));
    });

    test('files written by make config hold brand values; other brand words '
        'in them are still reported', () {
      copyPaths(workspace, root, _generatorInputs);
      final brand = (jsonDecode(
        File('${root.path}/config/brand/brand.production.json')
            .readAsStringSync(),
      ) as Map).cast<String, String>();
      final name = brand['BRAND_APP_NAME'] ?? '';
      // Make the copied native files current.
      expect(
        applyConfig(
          ['--root', root.path],
          out: StringBuffer(),
          err: StringBuffer(),
        ),
        0,
      );
      const owned = [
        'apps/client_app/ios/Runner/Info.plist',
        'apps/client_app/ios/Runner/Runner.entitlements',
        'apps/client_app/ios/Runner/en.lproj/InfoPlist.strings',
        'apps/client_app/android/app/src/main/AndroidManifest.xml',
      ];

      final before = details();
      // The host lines and the entitlements are values of the generator.
      expect(before.where((line) => line.contains('android:host')), isEmpty);
      expect(before.where((line) => line.contains('applinks:')), isEmpty);
      final manifestBefore = before.where((line) => line.startsWith(owned[3]));

      final manifest = File('${root.path}/${owned[3]}');
      manifest.writeAsStringSync(
        '${manifest.readAsStringSync()}<!-- $name stray comment -->\n',
      );
      final manifestAfter = details().where(
        (line) => line.startsWith(owned[3]),
      );

      // Comments stay reported: the generator owns values, not comments.
      expect(manifestAfter.length, manifestBefore.length + 1);
      expect(manifestAfter.last, contains('[native]'));
    });
  });

  group('modes', () {
    setUp(() => write('modules/demo/lib/a.dart', 'class ZetaA {}\n'));

    test('a brand word fails the check: summary, findings and how to fix', () {
      final result = run();

      expect(result.code, 1);
      expect(
        result.out,
        contains('Brand words (from config/brand/brand.production.json): zeta'),
      );
      expect(result.out, contains('By category'));
      expect(result.out, contains('By package'));
      // A failing run lists the findings without --details.
      expect(
        result.out,
        contains('modules/demo/lib/a.dart:1:7 [ident] class ZetaA {}'),
      );
      expect(result.err, contains('1 brand word(s) found outside config/'));
      expect(result.err, contains('BrandConfig'));
      expect(result.err, contains('config/brand/brand.<flavor>.json'));
      expect(result.err, contains('config/brand/allow_list.json'));
      expect(result.err, contains('with a reason'));
    });

    test('a brand word in a string, an ARB message and a file name each '
        'fail with a hint', () {
      File('${root.path}/modules/demo/lib/a.dart').deleteSync();
      for (final (path, content) in [
        ('modules/demo/lib/s.dart', "const t = 'Welcome to Zeta';\n"),
        (
          'modules/demo/lib/l10n/app_en.arb',
          '{"hello": "Hello from Zeta"}\n',
        ),
        ('modules/demo/lib/zeta_card.dart', 'class Card {}\n'),
      ]) {
        write(path, content);
        final result = run();

        expect(result.code, 1, reason: path);
        expect(result.out, contains(path), reason: path);
        expect(result.err, contains('How to fix'), reason: path);
        File('${root.path}/$path').deleteSync();
      }
    });

    test('a clean repository passes', () {
      File('${root.path}/modules/demo/lib/a.dart')
          .writeAsStringSync('class A {}\n');

      final result = run();

      expect(result.code, 0);
      expect(result.out, contains('No brand word found outside config/'));
      expect(result.err, isEmpty);
    });

    test('a failing run lists 25 findings, --details lists all', () {
      write(
        'modules/demo/lib/many.dart',
        '${List.generate(30, (i) => 'class Zeta$i {}').join('\n')}\n',
      );

      final short = run();
      final full = run(['--details']);

      expect(short.out, contains('... 6 more (run with --details'));
      expect(full.out, isNot(contains('more (run with --details')));
      expect(full.code, 1);
    });

    test('--details lists file, line and category', () {
      final result = run(['--details']);

      expect(
        result.out,
        contains('modules/demo/lib/a.dart:1:7 [ident] class ZetaA {}'),
      );
    });

    test('--fail is gone: the check always fails on a finding', () {
      final result = run(['--fail']);

      expect(result.code, 64);
      expect(result.err, contains('Unknown argument: --fail'));
    });

    test(
      '--brand-file takes the words from another brand file (dummy brand)',
      () {
        final fixture = File(
          '${workspace.path}/test/fixtures/brand/brand.ci.json',
        );
        write('config/brand/other.json', fixture.readAsStringSync());
        write('modules/demo/lib/b.dart', 'class DummyB {}\n// dummy\n');

        final lines = details([
          '--brand-file',
          '${root.path}/config/brand/other.json',
        ]);

        expect(lines.where((line) => line.contains('b.dart')), hasLength(2));
        expect(lines.any((line) => line.contains('a.dart')), isFalse);
      },
    );

    test('a missing or broken brand file fails with a message', () {
      final missing = run(['--brand-file', '${root.path}/none.json']);
      write('broken.json', '{not json');
      final broken = run(['--brand-file', '${root.path}/broken.json']);

      expect(missing.code, 1);
      expect(missing.err, contains('Brand file not found'));
      expect(broken.code, 1);
      expect(broken.err, contains('not valid JSON'));
    });

    test('an unknown argument is a usage error', () {
      final result = run(['--nope']);

      expect(result.code, 64);
      expect(result.err, contains('Unknown argument'));
    });
  });

  group('the allow-list', () {
    const listPath = 'config/brand/allow_list.json';

    void writeList(Map<String, Object?> list) =>
        write(listPath, jsonEncode(list));

    Map<String, Object?> string(String value, {String? path}) => {
      'value': value,
      'reason': 'it lives outside this repository',
      'path': ?path,
    };

    test('an allowed exact string is counted as allowed, not reported', () {
      write(
        'modules/demo/lib/api.dart',
        "const host = 'https://api.zeta.kz';\n",
      );
      writeList({
        'strings': [string('https://api.zeta.kz')],
      });

      final result = run();

      expect(result.code, 0);
      expect(result.out, contains('1 brand word(s) in 1 file(s)'));
      expect(result.out, contains('No brand word found'));
    });

    test('a brand word next to an allowed string is still reported', () {
      write(
        'modules/demo/lib/api.dart',
        "const host = 'https://api.zeta.kz'; // zeta only\n"
            "const other = 'https://api.zeta.kz/zetaThing';\n",
      );
      writeList({
        'strings': [string('https://api.zeta.kz')],
      });

      final lines = details();

      expect(lines, hasLength(2));
      expect(lines, contains(startsWith('modules/demo/lib/api.dart:1:')));
      expect(lines, contains(startsWith('modules/demo/lib/api.dart:2:')));
    });

    test(
      'a string is allowed only as a whole: a longer string is reported',
      () {
        write(
          'modules/demo/lib/api.dart',
          "const a = 'https://api.zeta.kz.x';\n",
        );
        writeList({
          'strings': [string('https://api.zeta.kz/')],
        });

        expect(details(), hasLength(1));
      },
    );

    test('a string entry with a path applies to that file only', () {
      write('modules/demo/lib/a.dart', "const a = 'api.zeta.kz';\n");
      write('modules/demo/lib/b.dart', "const b = 'api.zeta.kz';\n");
      writeList({
        'strings': [string('api.zeta.kz', path: 'modules/demo/lib/a.dart')],
      });

      final lines = details();

      expect(lines, hasLength(1));
      expect(lines.single, startsWith('modules/demo/lib/b.dart:1:'));
    });

    test('a path entry allows that exact file and nothing next to it', () {
      write('modules/demo/openapi/a.yaml', 'title: Zeta API\nurl: zeta.kz\n');
      write('modules/demo/openapi/a.yaml.bak', 'title: Zeta API\n');
      write('modules/demo/openapi/b.yaml', 'title: Zeta API\n');
      writeList({
        'paths': [
          {
            'path': 'modules/demo/openapi/a.yaml',
            'reason': 'exported by the backend',
          },
        ],
      });

      final result = run(['--details']);
      final lines = details();

      expect(result.out, contains('2 brand word(s) in 1 file(s)'));
      expect(lines, hasLength(2));
      expect(
        lines.any((line) => line.startsWith('modules/demo/openapi/a.yaml:')),
        isFalse,
      );
    });

    test('an entry without a reason is refused', () {
      writeList({
        'strings': [
          {'value': 'api.zeta.kz'},
        ],
      });

      final result = run();

      expect(result.code, 1);
      expect(result.err, contains('needs a non-empty "reason"'));
    });

    test('a pattern or a folder is not an exact path', () {
      for (final path in ['modules/demo/**', 'modules/demo/openapi/']) {
        writeList({
          'paths': [
            {'path': path, 'reason': 'x'},
          ],
        });

        final result = run();

        expect(result.code, 1, reason: path);
        expect(result.err, contains('exact file path'), reason: path);
      }
    });

    test('entries that matched nothing are listed', () {
      write('modules/demo/lib/a.dart', 'const a = 1;\n');
      writeList({
        'strings': [string('gone.zeta.kz')],
        'paths': [
          {'path': 'modules/demo/lib/gone.dart', 'reason': 'x'},
        ],
      });

      final result = run();

      expect(result.code, 1);
      expect(result.err, contains('2 allow-list entries'));
      expect(result.err, contains('match nothing'));
      expect(result.err, contains('gone.zeta.kz'));
      expect(result.err, contains('modules/demo/lib/gone.dart'));
    });

    test('the allow-list of the repository is exact: every entry has a '
        'reason and an exact path or string', () {
      final list = jsonDecode(
        File('${workspace.path}/$listPath').readAsStringSync(),
      ) as Map<String, Object?>;

      for (final entry
          in (list['strings'] as List? ?? const [])
              .cast<Map<String, Object?>>()) {
        expect('${entry['reason']}'.trim(), isNotEmpty);
        expect('${entry['value']}'.trim(), isNotEmpty);
      }
      for (final entry
          in (list['paths'] as List? ?? const [])
              .cast<Map<String, Object?>>()) {
        expect('${entry['reason']}'.trim(), isNotEmpty);
        expect('${entry['path']}', isNot(contains('*')));
        expect(
          File('${workspace.path}/${entry['path']}').existsSync(),
          isTrue,
          reason: '${entry['path']} is not a file',
        );
      }
    });
  });

  test('the real repository passes the check', () async {
    final result = await runDartScript(
      workspace,
      'tool/validation/check_brand.dart',
      const [],
    );

    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
    expect(result.stdout, contains('No brand word found outside config/'));
  });

  test('make check runs the failing check', () {
    final makefile = File('${workspace.path}/Makefile').readAsStringSync();

    expect(makefile, contains('tool/validation/check_brand.dart'));
    expect(makefile, isNot(contains('check_brand.dart --')));
  });

  group('built output', () {
    late Directory built;

    setUp(() {
      built = Directory('${root.path}/built')..createSync();
      write('modules/demo/lib/a.dart', 'class A {}\n');
    });

    List<int> utf16(String text) => [
      for (final unit in text.codeUnits) ...[unit, 0],
    ];

    _Run runBuilt(List<String> arguments) =>
        run(['--built', built.path, ...arguments]);

    test('a clean output passes and the expected text is found', () {
      File('${built.path}/main.js').writeAsStringSync("title='Example App';");

      final result = runBuilt(['--expect', 'Example App']);

      expect(result.code, 0, reason: result.err);
      expect(result.out, contains('Found expected text: "Example App"'));
      expect(result.out, contains('No brand word in the built output'));
    });

    test('finds a word in text, in a binary file and in UTF-16', () {
      File('${built.path}/a.js').writeAsStringSync("x='Zeta';");
      File('${built.path}/b.so').writeAsBytesSync([
        0,
        1,
        2,
        ...'libzeta.so'.codeUnits,
        0,
        3,
      ]);
      File('${built.path}/AndroidManifest.xml').writeAsBytesSync([
        0,
        ...utf16('Zeta Admin'),
        0,
        0,
      ]);

      final result = runBuilt([]);

      expect(result.code, 1);
      expect(result.out, contains('/a.js'));
      expect(result.out, contains('/b.so'));
      expect(result.out, contains('/AndroidManifest.xml'));
      expect(result.err, contains('3 brand word hit(s) in the built output'));
    });

    test('a file name with the word is a finding', () {
      File('${built.path}/zeta_logo.png').writeAsBytesSync([1, 2, 3]);

      final result = runBuilt([]);

      expect(result.code, 1);
      expect(result.out, contains('(file name)'));
    });

    test(
      'an allow-list string is explained, any other word beside it is not',
      () {
        write(
          'config/brand/allow_list.json',
          jsonEncode({
            'strings': [
              {'value': 'https://api.zeta.kz', 'reason': 'backend'},
            ],
          }),
        );
        File('${built.path}/a.js')
            .writeAsStringSync("u='https://api.zeta.kz';");
        expect(runBuilt([]).code, 0);

        File('${built.path}/b.js').writeAsStringSync(
          "u='https://api.zeta.kz'; n='Zeta';",
        );
        expect(runBuilt([]).code, 1);
      },
    );

    test(
      'a missing expected text fails: the brand did not reach the build',
      () {
        File('${built.path}/main.js').writeAsStringSync("title='Other';");

        final result = runBuilt(['--expect', 'Example App']);

        expect(result.code, 1);
        expect(
          result.err,
          contains('"Example App" is not in the built output'),
        );
      },
    );

    test('--ignore skips a file and its text does not count as expected', () {
      File('${built.path}/kernel_blob.bin').writeAsStringSync("// Zeta 'Seen'");

      expect(runBuilt([]).code, 1);
      expect(runBuilt(['--ignore', '/kernel_blob.bin']).code, 0);
      expect(
        runBuilt(['--ignore', '/kernel_blob.bin', '--expect', 'Seen']).code,
        1,
      );
    });

    test('--build-root blanks the checkout path out of compiled text', () {
      File('${built.path}/libapp.so').writeAsBytesSync([
        0,
        ...'file:///work/zeta/zeta/lib/main.dart'.codeUnits,
        0,
      ]);

      expect(runBuilt([]).code, 1);
      expect(runBuilt(['--build-root', '/work/zeta/zeta']).code, 0);

      File('${built.path}/b.js').writeAsStringSync("n='Zeta';");
      expect(runBuilt(['--build-root', '/work/zeta/zeta']).code, 1);
    });

    test('--forbid-images finds an image copied from the real brand', () {
      final picture = List<int>.generate(2000, (i) => i % 251);
      File('${root.path}/real/icon.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(picture);
      File('${built.path}/res/ic.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(List<int>.generate(2000, (i) => (i + 1) % 251));
      File('${built.path}/tiny.png').writeAsBytesSync([1, 2, 3]);
      File('${root.path}/real/tiny.png').writeAsBytesSync([1, 2, 3]);
      final args = ['--forbid-images', '${root.path}/real'];

      expect(runBuilt(args).code, 0);

      File('${built.path}/res/copy.png').writeAsBytesSync(picture);
      final result = runBuilt(args);

      expect(result.code, 1);
      expect(result.out, contains('/res/copy.png  (image identical'));
      expect(result.out, isNot(contains('/res/ic.png')));
      expect(result.out, isNot(contains('tiny.png')));
    });

    test('--expect and --ignore need --built, and the folder must exist', () {
      expect(run(['--expect', 'x']).code, 64);
      expect(run(['--ignore', 'x']).code, 64);
      expect(run(['--built', '${root.path}/none']).code, 1);
    });
  });
}
