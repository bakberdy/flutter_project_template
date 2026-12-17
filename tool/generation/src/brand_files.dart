import 'dart:convert';
import 'dart:io';

import 'outputs.dart';

/// The flavor whose brand file feeds the native files that exist once for
/// all flavors: `Info.plist`, `InfoPlist.strings`, the Android manifest, the
/// entitlements and the admin web files.
const sharedFlavor = 'production';

/// Every brand key starts with this prefix, so it cannot collide with an
/// `Env` key.
const brandKeyPrefix = 'BRAND_';

/// The keys every brand file must hold; `BrandConfig` has one constant each.
const requiredBrandKeys = [
  'BRAND_APP_NAME',
  'BRAND_ADMIN_APP_NAME',
  'BRAND_ORGANIZATION',
  'BRAND_BUNDLE_ID',
  'BRAND_IOS_TEAM_ID',
  'BRAND_LOGO_ICON',
  'BRAND_LOGO_ICON_FOREGROUND',
  'BRAND_LOGO_ICON_MONOCHROME',
  'BRAND_ADMIN_ICON_MASKABLE_192',
  'BRAND_ADMIN_ICON_MASKABLE_512',
  'BRAND_WEB_URL',
  'BRAND_COMPLAINT_EMAIL',
  'BRAND_DEEP_LINK_HOSTS',
];

/// The keys whose value is a repository-relative file path that must exist.
const brandPathKeys = [
  'BRAND_LOGO_ICON',
  'BRAND_LOGO_ICON_FOREGROUND',
  'BRAND_LOGO_ICON_MONOCHROME',
  'BRAND_ADMIN_ICON_MASKABLE_192',
  'BRAND_ADMIN_ICON_MASKABLE_512',
];

/// The brand values of one flavor.
final class BrandFile {
  BrandFile(this.flavor, this.path, this.values);

  final String flavor;

  /// Repository-relative path of the file.
  final String path;
  final Map<String, String> values;

  String operator [](String key) {
    final value = values[key];
    if (value == null) throw ConfigException('$path: $key is missing.');
    return value;
  }

  /// The hosts of `BRAND_DEEP_LINK_HOSTS`, in file order.
  List<String> get deepLinkHosts => [
    for (final host in this['BRAND_DEEP_LINK_HOSTS'].split(','))
      if (host.trim().isNotEmpty) host.trim(),
  ];
}

final _brandFileName = RegExp(r'^brand\.([a-z0-9_-]+)\.json$');

/// Loads `config/brand/brand.<flavor>.json` for every flavor and validates
/// them: flat string values, the `BRAND_` prefix, every required key, the same
/// keys in every file, existing logo paths and no key shared with `Env`.
List<BrandFile> loadBrandFiles(Directory root) {
  final directory = Directory('${root.path}/config/brand');
  final files = <BrandFile>[];
  final flavors = <String, String>{};
  if (directory.existsSync()) {
    for (final entity in directory.listSync()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      final flavor = _brandFileName.firstMatch(name)?.group(1);
      if (flavor != null) flavors[flavor] = name;
    }
  }
  if (flavors.isEmpty) {
    throw ConfigException('No config/brand/brand.<flavor>.json file found.');
  }
  for (final flavor in flavors.keys.toList()..sort()) {
    final path = 'config/brand/${flavors[flavor]}';
    final Object? decoded;
    try {
      decoded = jsonDecode(File('${root.path}/$path').readAsStringSync());
    } on FormatException catch (error) {
      throw ConfigException('$path is not valid JSON: ${error.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw ConfigException('$path must be a flat JSON object.');
    }
    final values = <String, String>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is! String) {
        throw ConfigException(
          '$path: ${entry.key} must be a string. Defines carry flat strings '
          'only; BrandConfig converts them.',
        );
      }
      if (!entry.key.startsWith(brandKeyPrefix)) {
        throw ConfigException(
          '$path: ${entry.key} must start with $brandKeyPrefix.',
        );
      }
      values[entry.key] = value;
    }
    files.add(BrandFile(flavor, path, values));
  }

  if (!files.any((file) => file.flavor == sharedFlavor)) {
    throw ConfigException(
      'config/brand/brand.$sharedFlavor.json is required: the native files '
      'shared by all flavors are written from it.',
    );
  }

  final reference = files.first;
  for (final file in files) {
    for (final key in requiredBrandKeys) {
      if ((file.values[key] ?? '').isEmpty) {
        throw ConfigException('${file.path}: $key is missing or empty.');
      }
    }
    final differs = {
      ...reference.values.keys.toSet().difference(file.values.keys.toSet()),
      ...file.values.keys.toSet().difference(reference.values.keys.toSet()),
    };
    if (differs.isNotEmpty) {
      throw ConfigException(
        '${file.path} and ${reference.path} hold different keys: '
        '${(differs.toList()..sort()).join(', ')}. Values common to both '
        'flavors are repeated in both files.',
      );
    }
    for (final key in brandPathKeys) {
      if (!File('${root.path}/${file[key]}').existsSync()) {
        throw ConfigException(
          '${file.path}: $key points to ${file[key]}, '
          'which does not exist.',
        );
      }
    }
  }

  _checkEnvCollisions(root, reference);
  return files;
}

final _envKeyInSource = RegExp(r"fromEnvironment\(\s*'([A-Za-z0-9_]+)'");

/// V1: two define files given to one command share a namespace, the later
/// file wins. Fails when a brand key is also an `Env` key.
void _checkEnvCollisions(Directory root, BrandFile brand) {
  final envKeys = <String>{};
  final envSource = File('${root.path}/modules/core/lib/config/env.dart');
  if (envSource.existsSync()) {
    for (final match in _envKeyInSource.allMatches(
      envSource.readAsStringSync(),
    )) {
      final key = match.group(1);
      if (key != null) envKeys.add(key);
    }
  }
  final envDirectory = Directory('${root.path}/config/env');
  if (envDirectory.existsSync()) {
    for (final entity in envDirectory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      try {
        final decoded = jsonDecode(entity.readAsStringSync());
        if (decoded is Map<String, Object?>) envKeys.addAll(decoded.keys);
      } on FormatException {
        // An env file with a syntax error is not this check's concern.
      }
    }
  }
  final shared = (brand.values.keys.toSet().intersection(envKeys).toList()
    ..sort());
  if (shared.isNotEmpty) {
    throw ConfigException(
      'A brand key and an Env key share a name: ${shared.join(', ')}. '
      'Both define files go to one command and the later file wins, so the '
      'names must differ.',
    );
  }
}
