import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

const _manifestPath =
    'apps/client_app/android/app/src/main/AndroidManifest.xml';
const _entitlementsPath = 'apps/client_app/ios/Runner/Runner.entitlements';

/// Writes the deep-link hosts into the Android manifest (app links) and the
/// iOS entitlements (associated domains), patching the host lines in place.
List<Output> deepLinkOutputs(Directory root, List<BrandFile> brands) {
  final hosts = brands
      .firstWhere((brand) => brand.flavor == sharedFlavor)
      .deepLinkHosts;
  if (hosts.isEmpty) {
    throw ConfigException('BRAND_DEEP_LINK_HOSTS holds no host.');
  }

  final manifest = patch(
    readSource(root, _manifestPath),
    RegExp(
      r'([ \t]*)<data android:host="[^"]*"/>\n(?:[ \t]*<data android:host="[^"]*"/>\n)*',
    ),
    (match) =>
        hosts.map((h) => '${match.group(1)}<data android:host="$h"/>\n').join(),
    path: _manifestPath,
    what: 'the <data android:host> lines',
  );
  final entitlements = patch(
    readSource(root, _entitlementsPath),
    RegExp(
      r'([ \t]*)<string>applinks:[^<]*</string>\n(?:[ \t]*<string>applinks:[^<]*</string>\n)*',
    ),
    (match) => hosts
        .map((h) => '${match.group(1)}<string>applinks:$h</string>\n')
        .join(),
    path: _entitlementsPath,
    what: 'the applinks: lines',
  );
  return [
    TextOutput(_manifestPath, manifest),
    TextOutput(_entitlementsPath, entitlements),
  ];
}
