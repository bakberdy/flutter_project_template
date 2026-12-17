import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import '../../../tool/generation/apply_config.dart';
import '../../../tool/generation/src/png.dart';
import '../support/workspace_fixture.dart';

/// The native files and inputs `apply_config.dart` reads and writes.
const _inputs = [
  'config/brand',
  'config/env/client/config.example.json',
  'config/env/admin/config.example.json',
  'modules/core/lib/config/env.dart',
  'apps/client_app/ios/Runner/Info.plist',
  'apps/client_app/ios/Runner/Runner.entitlements',
  'apps/client_app/ios/Runner/en.lproj/InfoPlist.strings',
  'apps/client_app/ios/Runner/kk.lproj/InfoPlist.strings',
  'apps/client_app/ios/Runner/ru.lproj/InfoPlist.strings',
  'apps/client_app/android/app/src/main/AndroidManifest.xml',
  'apps/admin_app/web',
  'config/design',
  'modules/design_system/pubspec.yaml',
  'modules/design_system/assets/fonts',
  'modules/design_system/lib/src/foundation/tokens/ds_palette.g.dart',
];

const _script = 'tool/generation/apply_config.dart';

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('apply_config_');
    copyPaths(workspace, root, _inputs);
  });

  tearDown(() => root.deleteSync(recursive: true));

  /// Runs the generator in this process, which avoids compiling the script
  /// for every case.
  Future<_Run> run([List<String> arguments = const []]) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = applyConfig(
      ['--root', root.path, ...arguments],
      out: out,
      err: err,
    );
    return _Run(code, '$out', '$err');
  }

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  /// A value of the committed brand file of [flavor], so no expected value
  /// names the product.
  String brand(String flavor, String key) {
    final file = File('${workspace.path}/config/brand/brand.$flavor.json');
    final values = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    return '${values[key]}';
  }

  List<String> productionHosts() => brand(
    'production',
    'BRAND_DEEP_LINK_HOSTS',
  ).split(',').map((host) => host.trim()).toList();

  void write(String path, String content) =>
      File('${root.path}/$path').writeAsStringSync(content);

  void editBrand(String flavor, Map<String, String> changes) {
    final path = 'config/brand/brand.$flavor.json';
    final values = jsonDecode(read(path)) as Map<String, Object?>;
    write(path, '${jsonEncode({...values, ...changes})}\n');
  }

  /// Every file the generator owns, read as bytes.
  Map<String, List<int>> snapshot() => {
    for (final path in [
      'config/brand/client/development/app_identity.xcconfig',
      'config/brand/client/production/app_identity.xcconfig',
      'apps/client_app/ios/Runner/Info.plist',
      'apps/client_app/ios/Runner/Runner.entitlements',
      'apps/client_app/ios/Runner/en.lproj/InfoPlist.strings',
      'apps/client_app/ios/Runner/kk.lproj/InfoPlist.strings',
      'apps/client_app/ios/Runner/ru.lproj/InfoPlist.strings',
      'apps/client_app/android/app/src/main/AndroidManifest.xml',
      'apps/admin_app/web/index.html',
      'apps/admin_app/web/manifest.json',
      'apps/admin_app/web/firebase-messaging-sw.js',
      'apps/admin_app/web/favicon.png',
      'apps/admin_app/web/icons/Icon-192.png',
      'apps/admin_app/web/icons/Icon-512.png',
    ])
      path: File('${root.path}/$path').readAsBytesSync(),
  };

  test(
    'the committed native files are current (the committed brand is '
    'unchanged)',
    () async {
      // Runs on the real checkout: the committed native files must equal what
      // the committed brand files generate.
      final result = await runDartScript(workspace, _script, ['--check']);
      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(result.stdout, contains('Config is current'));
    },
  );

  test('writes nothing when the output is current, and a second run changes '
      'nothing', () async {
    final before = snapshot();

    final first = await run();
    final second = await run();

    expect(first.exitCode, 0, reason: first.stderr);
    expect(first.stdout, contains('nothing to write'));
    expect(second.exitCode, 0);
    expect(snapshot().keys, before.keys);
    for (final entry in snapshot().entries) {
      expect(entry.value, before[entry.key], reason: entry.key);
    }
  });

  test('a brand edit reaches every native file', () async {
    editBrand('production', {
      'BRAND_APP_NAME': 'Acme & Co',
      'BRAND_ADMIN_APP_NAME': 'Acme Admin',
      'BRAND_BUNDLE_ID': 'com.acme.app',
      'BRAND_ORGANIZATION': 'com.acme',
      'BRAND_DEEP_LINK_HOSTS': 'acme.example, www.acme.example',
    });

    final result = await run();
    expect(result.exitCode, 0, reason: result.stderr);

    expect(
      read('config/brand/client/production/app_identity.xcconfig'),
      'APP_DISPLAY_NAME = Acme & Co\n'
      'PRODUCT_BUNDLE_IDENTIFIER = com.acme.app\n'
      'ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon-production\n'
      'LAUNCH_SCREEN_STORYBOARD = LaunchScreenProduction\n'
      'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements\n'
      'GOOGLE_REVERSED_CLIENT_ID = com.acme.google.unconfigured\n',
    );
    // The development file keeps its own name.
    expect(
      read('config/brand/client/development/app_identity.xcconfig'),
      startsWith(
        'APP_DISPLAY_NAME = ${brand('development', 'BRAND_APP_NAME')}\n',
      ),
    );
    expect(
      read('apps/client_app/ios/Runner/Info.plist'),
      allOf(
        contains('The app adds an event you join'),
        isNot(contains(brand('production', 'BRAND_APP_NAME'))),
        isNot(contains('Acme')),
      ),
    );
    expect(
      read('apps/client_app/ios/Runner/ru.lproj/InfoPlist.strings'),
      startsWith('"NSCalendarsUsageDescription" = "Приложение добавляет'),
    );
    expect(
      read('apps/client_app/ios/Runner/en.lproj/InfoPlist.strings'),
      contains(r'only when you tap \"Add to calendar\"'),
    );
    final manifest = read(
      'apps/client_app/android/app/src/main/AndroidManifest.xml',
    );
    expect(manifest, contains('<data android:host="acme.example"/>'));
    expect(manifest, contains('<data android:host="www.acme.example"/>'));
    expect(manifest, isNot(contains(productionHosts().first)));
    final entitlements = read('apps/client_app/ios/Runner/Runner.entitlements');
    expect(entitlements, contains('<string>applinks:acme.example</string>'));
    expect(
      entitlements,
      contains('<string>applinks:www.acme.example</string>'),
    );
    final index = read('apps/admin_app/web/index.html');
    expect(index, contains('<title>Acme Admin</title>'));
    expect(index, contains('content="Acme &amp; Co staff administration."'));
    final webManifest = jsonDecode(
      read('apps/admin_app/web/manifest.json'),
    ) as Map<String, Object?>;
    expect(webManifest['name'], 'Acme Admin');
    expect(webManifest['short_name'], 'Acme Admin');
    expect(webManifest['description'], 'Acme & Co staff administration.');
    expect(
      read('apps/admin_app/web/firebase-messaging-sw.js'),
      contains('var DEFAULT_TITLE = "Acme & Co";'),
    );
  });

  test(
    '--check fails on a stale file and passes once the config is written',
    () async {
      editBrand('production', {'BRAND_APP_NAME': 'Other Name'});

      final stale = await run(['--check']);
      expect(stale.exitCode, 1);
      expect(
        stale.stderr,
        allOf(
          contains('Config is stale'),
          contains('config/brand/client/production/app_identity.xcconfig'),
          contains('make config'),
        ),
      );
      // --check writes nothing.
      expect(
        read('config/brand/client/production/app_identity.xcconfig'),
        startsWith(
          'APP_DISPLAY_NAME = ${brand('production', 'BRAND_APP_NAME')}\n',
        ),
      );

      await run();
      final current = await run(['--check']);
      expect(current.exitCode, 0, reason: current.stderr);
    },
  );

  test('--check reports a hand edit of a generated native file', () async {
    const manifestPath =
        'apps/client_app/android/app/src/main/AndroidManifest.xml';
    write(
      manifestPath,
      read(manifestPath).replaceAll(productionHosts().last, 'x.test'),
    );

    final result = await run(['--check']);

    expect(result.exitCode, 1);
    expect(result.stderr, contains(manifestPath));
  });

  test('fails when a brand key and an Env key share a name', () async {
    const envPath = 'modules/core/lib/config/env.dart';
    write(
      envPath,
      "${read(envPath)}\nconst x = String.fromEnvironment('BRAND_APP_NAME');\n",
    );

    final result = await run();

    expect(result.exitCode, 1);
    expect(
      result.stderr,
      allOf(contains('share a name'), contains('BRAND_APP_NAME')),
    );
  });

  test('fails when a brand key is also a key of an env file', () async {
    const path = 'config/env/client/config.example.json';
    final env = jsonDecode(read(path)) as Map<String, Object?>;
    write(path, jsonEncode({...env, 'BRAND_WEB_URL': 'x'}));

    final result = await run();

    expect(result.exitCode, 1);
    expect(result.stderr, contains('BRAND_WEB_URL'));
  });

  test('fails on a brand key without the prefix, a non-string value and '
      'differing key sets', () async {
    editBrand('development', {'APP_NAME': 'x'});
    var result = await run();
    expect(result.exitCode, 1);
    expect(result.stderr, contains('must start with BRAND_'));

    write(
      'config/brand/brand.development.json',
      read('config/brand/brand.production.json').replaceFirst(
        '"BRAND_APP_NAME": "${brand('production', 'BRAND_APP_NAME')}"',
        '"BRAND_APP_NAME": 5',
      ),
    );
    result = await run();
    expect(result.exitCode, 1);
    expect(result.stderr, contains('must be a string'));

    editBrand('development', {'BRAND_EXTRA': 'x'});
    write(
      'config/brand/brand.development.json',
      read('config/brand/brand.production.json').replaceFirst(
        '"BRAND_WEB_URL": "${brand('production', 'BRAND_WEB_URL')}",',
        '',
      ),
    );
    result = await run();
    expect(result.exitCode, 1);
    expect(result.stderr, contains('BRAND_WEB_URL'));
  });

  test('fails when a logo path does not exist', () async {
    editBrand('production', {'BRAND_LOGO_ICON': 'config/brand/missing.png'});

    final result = await run();

    expect(result.exitCode, 1);
    expect(result.stderr, contains('config/brand/missing.png'));
  });

  group('the reversed Google client id (D38)', () {
    const envDirectory = 'config/env/client';

    test('is derived from GOOGLE_IOS_CLIENT_ID of the flavor', () async {
      write(
        '$envDirectory/config.production.json',
        jsonEncode({
          'GOOGLE_IOS_CLIENT_ID': '123456-abcdef.apps.googleusercontent.com',
        }),
      );

      final result = await run();

      expect(result.exitCode, 0, reason: result.stderr);
      expect(
        read('config/brand/client/production/app_identity.xcconfig'),
        contains(
          'GOOGLE_REVERSED_CLIENT_ID = '
          'com.googleusercontent.apps.123456-abcdef\n',
        ),
      );
      // The other flavor has no env file and keeps the placeholder.
      expect(
        read('config/brand/client/development/app_identity.xcconfig'),
        contains(
          'GOOGLE_REVERSED_CLIENT_ID = '
          '${brand('development', 'BRAND_ORGANIZATION')}.google.unconfigured\n',
        ),
      );
      expect((await run(['--check'])).exitCode, 0);
    });

    test(
      'a missing env file gives the placeholder under the organization',
      () async {
        expect(
          File('${root.path}/$envDirectory/config.production.json')
              .existsSync(),
          isFalse,
        );

        final result = await run(['--check']);

        expect(result.exitCode, 0, reason: result.stderr);
      },
    );

    test('the example file (empty id) gives the placeholder', () async {
      File('${root.path}/$envDirectory/config.example.json').copySync(
        '${root.path}/$envDirectory/config.production.json',
      );

      final result = await run(['--check']);

      expect(result.exitCode, 0, reason: result.stderr);
    });

    test('an id of another shape fails with a clear message', () async {
      write(
        '$envDirectory/config.production.json',
        jsonEncode({'GOOGLE_IOS_CLIENT_ID': 'not-a-client-id'}),
      );

      final result = await run();

      expect(result.exitCode, 1);
      expect(result.stderr, contains('GOOGLE_IOS_CLIENT_ID'));
    });
  });

  test(
    'fails with the name of the file when a native anchor is gone',
    () async {
      const path = 'apps/client_app/ios/Runner/Runner.entitlements';
      write(
        path,
        read(path)
            .replaceAll(RegExp(r'\s*<string>applinks:[^<]*</string>'), ''),
      );

      final result = await run();

      expect(result.exitCode, 1);
      expect(result.stderr, allOf(contains('Cannot find'), contains(path)));
    },
  );

  test('rebuilds the rounded admin icons from the maskable ones', () async {
    const icons = [
      'apps/admin_app/web/favicon.png',
      'apps/admin_app/web/icons/Icon-192.png',
      'apps/admin_app/web/icons/Icon-512.png',
    ];
    final expected = {
      for (final icon in icons) icon: _png('${root.path}/$icon'),
    };
    for (final icon in icons) {
      File('${root.path}/$icon').deleteSync();
    }

    final check = await run(['--check']);
    expect(check.exitCode, 1);
    final result = await run();
    expect(result.exitCode, 0, reason: result.stderr);

    for (final icon in icons) {
      final written = _png('${root.path}/$icon');
      expect(
        written.samePixelsAs(expected[icon] ?? written),
        isTrue,
        reason: icon,
      );
      expect(expected, contains(icon));
    }
    expect((await run(['--check'])).exitCode, 0);
  });

  test(
    'copies the maskable admin icons byte for byte from config/brand/admin',
    () async {
      const copies = {
        'config/brand/admin/Icon-maskable-192.png':
            'apps/admin_app/web/icons/Icon-maskable-192.png',
        'config/brand/admin/Icon-maskable-512.png':
            'apps/admin_app/web/icons/Icon-maskable-512.png',
      };
      for (final entry in copies.entries) {
        expect(
          File('${root.path}/${entry.value}').readAsBytesSync(),
          File('${root.path}/${entry.key}').readAsBytesSync(),
          reason: '${entry.value} is not the copy of ${entry.key}',
        );
        File('${root.path}/${entry.value}').deleteSync();
      }

      expect((await run(['--check'])).exitCode, 1);
      final result = await run();
      expect(result.exitCode, 0, reason: result.stderr);

      for (final entry in copies.entries) {
        expect(
          File('${root.path}/${entry.value}').readAsBytesSync(),
          File('${root.path}/${entry.key}').readAsBytesSync(),
        );
      }
      expect((await run(['--check'])).exitCode, 0);
    },
  );

  test('an unknown argument is a usage error', () async {
    final result = await run(['--nope']);
    expect(result.exitCode, 64);
  });

  group('png', () {
    test('encodes and decodes the same pixels', () {
      final rows = [
        for (var y = 0; y < 4; y++)
          Uint8List.fromList([for (var i = 0; i < 16; i++) (y * 16 + i) & 255]),
      ];
      final image = RgbaImage(4, 4, rows);

      final decoded = decodePng(encodePng(image));

      expect(decoded?.samePixelsAs(image), isTrue);
    });

    test('rounding makes the corner transparent and keeps the center', () {
      final opaque = RgbaImage(32, 32, [
        for (var y = 0; y < 32; y++)
          Uint8List.fromList([for (var i = 0; i < 128; i++) 255]),
      ]);

      final rounded = roundCorners(opaque);

      expect(rounded.rows[0][3], 0);
      expect(rounded.rows[16][16 * 4 + 3], 255);
    });
  });
}

final class _Run {
  const _Run(this.exitCode, this.stdout, this.stderr);

  final int exitCode;
  final String stdout;
  final String stderr;
}

RgbaImage _png(String path) {
  final image = readPng(path);
  if (image == null) throw StateError('Not an RGBA PNG: $path');
  return image;
}
