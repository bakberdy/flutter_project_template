import 'dart:convert';
import 'dart:io';

import 'package:brand/brand.dart';
import 'package:flutter_test/flutter_test.dart';

/// `BrandConfig` reads compile-time defines, so these tests only pass in a
/// run that received a brand file: `flutter test --dart-define-from-file=
/// config/brand/brand.production.json` (`run_all_tests.sh` and
/// `run_changed_tests.dart` do it). An empty value means an entry point forgot
/// the brand file.
void main() {
  final values = <String, String>{
    'BRAND_APP_NAME': BrandConfig.appName,
    'BRAND_ADMIN_APP_NAME': BrandConfig.adminAppName,
    'BRAND_ORGANIZATION': BrandConfig.organization,
    'BRAND_BUNDLE_ID': BrandConfig.bundleId,
    'BRAND_IOS_TEAM_ID': BrandConfig.iosTeamId,
    'BRAND_LOGO_ICON': BrandConfig.logoIcon,
    'BRAND_LOGO_ICON_FOREGROUND': BrandConfig.logoIconForeground,
    'BRAND_LOGO_ICON_MONOCHROME': BrandConfig.logoIconMonochrome,
    'BRAND_ADMIN_ICON_MASKABLE_192': BrandConfig.adminIconMaskable192,
    'BRAND_ADMIN_ICON_MASKABLE_512': BrandConfig.adminIconMaskable512,
    'BRAND_WEB_URL': BrandConfig.webUrl,
    'BRAND_COMPLAINT_EMAIL': BrandConfig.complaintEmail,
  };

  final repository = _repositoryRoot();
  final files = {
    'development': _read(repository, 'config/brand/brand.development.json'),
    'production': _read(repository, 'config/brand/brand.production.json'),
    'ci': _read(repository, 'test/fixtures/brand/brand.ci.json'),
  };

  test('BrandConfig has one constant for every key of the brand files', () {
    final constantKeys = {...values.keys, 'BRAND_DEEP_LINK_HOSTS'};
    for (final entry in files.entries) {
      expect(
        entry.value.keys.toSet(),
        constantKeys,
        reason: '${entry.key} brand file and BrandConfig hold different keys',
      );
    }
  });

  test('every brand value is present in this run', () {
    for (final entry in values.entries) {
      expect(
        entry.value,
        isNotEmpty,
        reason:
            '${entry.key} is empty: pass --dart-define-from-file=<brand file> '
            'to this run',
      );
    }
    expect(BrandConfig.deepLinkHosts, isNotEmpty);
  });

  test('the values are the ones of one committed brand file', () {
    final matching = files.entries.where(
      (file) => values.entries.every((v) => file.value[v.key] == v.value),
    );
    expect(
      matching,
      hasLength(1),
      reason: 'the defines match no brand file, or more than one',
    );
    final file = matching.single.value;
    expect(
      BrandConfig.deepLinkHosts,
      file['BRAND_DEEP_LINK_HOSTS']?.split(',').toSet(),
    );
  });

  test('deepLinkHosts splits the comma separated value and trims it', () {
    expect(BrandConfig.deepLinkHosts, isA<Set<String>>());
    expect(
      BrandConfig.deepLinkHosts.any((host) => host.contains(' ')),
      isFalse,
    );
  });
}

Map<String, String> _read(Directory root, String path) {
  final decoded = jsonDecode(File('${root.path}/$path').readAsStringSync());
  return (decoded as Map<String, Object?>).map(
    (key, value) => MapEntry(key, '$value'),
  );
}

Directory _repositoryRoot() {
  var current = Directory.current.absolute;
  while (!File('${current.path}/config/brand/brand.development.json')
      .existsSync()) {
    final parent = current.parent;
    if (parent.path == current.path) {
      throw StateError('Could not find the repository root.');
    }
    current = parent;
  }
  return current;
}
