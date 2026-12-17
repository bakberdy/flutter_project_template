import 'dart:io';

import 'package:client_auth/client_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _package = 'client_auth';

/// The file of a bundle key, wherever the tests were started.
File _file(String key) {
  final path = key.substring('packages/$_package/'.length);
  return File(
    Directory('modules/$_package').existsSync()
        ? 'modules/$_package/$path'
        : path,
  );
}

void main() {
  test('the scene is Update Required, files in this package', () {
    expect(
      {
        for (final scene in AppUpdateIllustration.values)
          scene.figmaType: scene.name,
      },
      {'Update Required': 'updateRequired'},
    );
    for (final scene in AppUpdateIllustration.values) {
      expect(scene.assetPath, startsWith('packages/$_package/assets/'));
      expect(_file(scene.assetPath).existsSync(), isTrue, reason: scene.name);
    }
  });

  test('every colour of every file is in the shared role map', () {
    final colour = RegExp('(?:fill|stroke)="(#[0-9A-Fa-f]{6})"');
    for (final scene in AppUpdateIllustration.values) {
      final svg = _file(scene.assetPath).readAsStringSync();
      final values = colour.allMatches(svg).map((m) => m.group(1) ?? '');
      expect(values, isNotEmpty, reason: scene.name);
      for (final value in values) {
        final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
        expect(
          IllustrationColors.roles.containsKey(argb) ||
              IllustrationColors.pinned.containsKey(argb),
          isTrue,
          reason: '${scene.name}: $value is unmapped',
        );
      }
    }
  });
}
