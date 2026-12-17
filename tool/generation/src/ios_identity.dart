import 'dart:convert';
import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

/// The entitlements file every flavor signs with (Sign in with Apple and the
/// associated domains).
const _entitlementsPath = 'Runner/Runner.entitlements';

const _googleIdSuffix = '.apps.googleusercontent.com';

/// Writes `config/brand/client/<flavor>/app_identity.xcconfig` for every
/// flavor. iOS, Gradle and Fastlane read the file as plain `KEY = value`
/// lines.
List<Output> iosIdentityOutputs(Directory root, List<BrandFile> brands) => [
  for (final brand in brands)
    TextOutput(
      'config/brand/client/${brand.flavor}/app_identity.xcconfig',
      _xcconfig(root, brand),
    ),
];

String _xcconfig(Directory root, BrandFile brand) {
  final flavor = brand.flavor;
  final storyboard =
      'LaunchScreen${flavor[0].toUpperCase()}${flavor.substring(1)}';
  final lines = {
    'APP_DISPLAY_NAME': brand['BRAND_APP_NAME'],
    'PRODUCT_BUNDLE_IDENTIFIER': brand['BRAND_BUNDLE_ID'],
    'ASSETCATALOG_COMPILER_APPICON_NAME': 'AppIcon-$flavor',
    'LAUNCH_SCREEN_STORYBOARD': storyboard,
    'CODE_SIGN_ENTITLEMENTS': _entitlementsPath,
    'GOOGLE_REVERSED_CLIENT_ID': reversedGoogleClientId(root, brand),
  };
  for (final entry in lines.entries) {
    final value = entry.value;
    if (value.contains(RegExp(r'[\n\r\\"$]')) || value.trim() != value) {
      throw ConfigException(
        'app_identity.xcconfig for $flavor: the value of ${entry.key} '
        '("$value") may not contain quotes, backslashes, "\$" or edge '
        'spaces, because Xcode, Gradle and Fastlane all parse the file.',
      );
    }
  }
  return '${lines.entries.map((e) => '${e.key} = ${e.value}').join('\n')}\n';
}

/// The reversed iOS client id of the flavor (D38): derived from
/// `GOOGLE_IOS_CLIENT_ID` of `config/env/client/config.<flavor>.json`, so the
/// two forms of one value are edited in one place. The env file holds keys and
/// is gitignored, so it can be missing (CI, a fresh checkout); then, as with
/// an empty id, a placeholder under the brand organization is written,
/// because an empty URL scheme fails App Store validation.
String reversedGoogleClientId(Directory root, BrandFile brand) {
  final placeholder = '${brand['BRAND_ORGANIZATION']}.google.unconfigured';
  final file = File(
    '${root.path}/config/env/client/config.${brand.flavor}.json',
  );
  if (!file.existsSync()) return placeholder;
  final Object? decoded;
  try {
    decoded = jsonDecode(file.readAsStringSync());
  } on FormatException catch (error) {
    throw ConfigException(
      'config/env/client/config.${brand.flavor}.json is not valid JSON: '
      '${error.message}',
    );
  }
  final id = decoded is Map<String, Object?>
      ? decoded['GOOGLE_IOS_CLIENT_ID']
      : null;
  if (id is! String || id.trim().isEmpty) return placeholder;
  final trimmed = id.trim();
  if (!trimmed.endsWith(_googleIdSuffix) ||
      trimmed.length == _googleIdSuffix.length) {
    throw ConfigException(
      'GOOGLE_IOS_CLIENT_ID of config/env/client/config.${brand.flavor}.json '
      'must look like <id>$_googleIdSuffix.',
    );
  }
  final prefix = trimmed.substring(0, trimmed.length - _googleIdSuffix.length);
  return 'com.googleusercontent.apps.$prefix';
}
