import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Nothing of the app goes into an Android backup or a transfer to another
/// device: the manifest turns backups off, and the rules for Android 12 and
/// newer exclude every domain from both modes.
void main() {
  final main = _androidMain();

  test('the manifest turns backups off and names the rules', () {
    final manifest = File('${main.path}/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:allowBackup="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  for (final mode in ['cloud-backup', 'device-transfer']) {
    test('$mode excludes every domain', () {
      final rules = File(
        '${main.path}/res/xml/data_extraction_rules.xml',
      ).readAsStringSync();
      final section = RegExp(
        '<$mode>(.*?)</$mode>',
        dotAll: true,
      ).firstMatch(rules)?.group(1);

      expect(section, isNotNull);
      expect(section, isNot(contains('<include')));
      for (final domain in [
        for (final prefix in ['', 'device_'])
          for (final name in ['root', 'file', 'database', 'sharedpref'])
            '$prefix$name',
        'external',
      ]) {
        expect(section, contains('<exclude domain="$domain" path="."/>'));
      }
    });
  }
}

/// The test runs in `apps/client_app` or in the repository root.
Directory _androidMain() {
  const path = 'android/app/src/main';
  final inApp = Directory(path);
  return inApp.existsSync() ? inApp : Directory('apps/client_app/$path');
}
