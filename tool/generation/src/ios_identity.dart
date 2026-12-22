import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

/// The entitlements file every flavor signs with (the associated domains
/// and push).
const _entitlementsPath = 'Runner/Runner.entitlements';

/// Writes `config/brand/client/<flavor>/app_identity.xcconfig` for every
/// flavor. iOS, Gradle and Fastlane read the file as plain `KEY = value`
/// lines.
List<Output> iosIdentityOutputs(Directory _, List<BrandFile> brands) => [
  for (final brand in brands)
    TextOutput(
      'config/brand/client/${brand.flavor}/app_identity.xcconfig',
      _xcconfig(brand),
    ),
];

String _xcconfig(BrandFile brand) {
  final flavor = brand.flavor;
  final storyboard =
      'LaunchScreen${flavor[0].toUpperCase()}${flavor.substring(1)}';
  final lines = {
    'APP_DISPLAY_NAME': brand['BRAND_APP_NAME'],
    'PRODUCT_BUNDLE_IDENTIFIER': brand['BRAND_BUNDLE_ID'],
    'ASSETCATALOG_COMPILER_APPICON_NAME': 'AppIcon-$flavor',
    'LAUNCH_SCREEN_STORYBOARD': storyboard,
    'CODE_SIGN_ENTITLEMENTS': _entitlementsPath,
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
