import 'dart:convert';
import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';
import 'png.dart';

const _webDirectory = 'apps/admin_app/web';

/// The description line of the admin web files, with the app name.
const _description = '{appName} staff administration.';

/// Writes the admin web files: `index.html`, `manifest.json` and the default
/// notification title of `firebase-messaging-sw.js` (patched in place) and the
/// rounded icons derived from the full-bleed maskable icons.
/// The admin has no flavor, so the shared flavor's brand file is used.
List<Output> adminWebOutputs(Directory root, List<BrandFile> brands) {
  final brand = brands.firstWhere((brand) => brand.flavor == sharedFlavor);
  return [
    _indexHtml(root, brand),
    _manifestJson(root, brand),
    _serviceWorker(root, brand),
    ..._icons(root, brand),
  ];
}

Output _indexHtml(Directory root, BrandFile brand) {
  const path = '$_webDirectory/index.html';
  final adminName = _htmlEscape(brand['BRAND_ADMIN_APP_NAME']);
  final description = _htmlEscape(
    _description.replaceAll('{appName}', brand['BRAND_APP_NAME']),
  );
  var html = readSource(root, path);
  html = patch(
    html,
    RegExp('(<meta name="description" content=")[^"]*(">)'),
    (m) => '${m.group(1)}$description${m.group(2)}',
    path: path,
    what: 'the description meta tag',
  );
  html = patch(
    html,
    RegExp('(<meta name="apple-mobile-web-app-title" content=")[^"]*(">)'),
    (m) => '${m.group(1)}$adminName${m.group(2)}',
    path: path,
    what: 'the apple-mobile-web-app-title meta tag',
  );
  html = patch(
    html,
    RegExp('(<title>)[^<]*(</title>)'),
    (m) => '${m.group(1)}$adminName${m.group(2)}',
    path: path,
    what: 'the <title> element',
  );
  return TextOutput(path, html);
}

Output _manifestJson(Directory root, BrandFile brand) {
  const path = '$_webDirectory/manifest.json';
  final adminName = jsonEncode(brand['BRAND_ADMIN_APP_NAME']);
  final description = jsonEncode(
    _description.replaceAll('{appName}', brand['BRAND_APP_NAME']),
  );
  var json = readSource(root, path);
  for (final entry in {
    'name': adminName,
    'short_name': adminName,
    'description': description,
  }.entries) {
    json = patch(
      json,
      RegExp(
        '^(    "${entry.key}": )"(?:[^"\\\\]|\\\\.)*"(,?)\$',
        multiLine: true,
      ),
      (m) => '${m.group(1)}${entry.value}${m.group(2)}',
      path: path,
      what: 'the "${entry.key}" member',
    );
  }
  return TextOutput(path, json);
}

/// The title staff web push shows when a message carries none: the app name.
/// The service worker cannot read compile-time defines, and the Firebase
/// settings file next to it is replaced by the deployment, so the generator
/// writes the line.
Output _serviceWorker(Directory root, BrandFile brand) {
  const path = '$_webDirectory/firebase-messaging-sw.js';
  final title = jsonEncode(brand['BRAND_APP_NAME']).replaceAll('<', r'\u003c');
  final script = patch(
    readSource(root, path),
    RegExp(r'^(var DEFAULT_TITLE = ).*(;)$', multiLine: true),
    (m) => '${m.group(1)}$title${m.group(2)}',
    path: path,
    what: 'the DEFAULT_TITLE line',
  );
  return TextOutput(path, script);
}

/// The two maskable icons (copies of the sources named in the brand file), the
/// rounded 192 and 512 px icons and the 32 px favicon, derived from the
/// full-bleed maskable icons (which stay as they are): the corner radius is
/// 22 % of the side.
List<Output> _icons(Directory root, BrandFile brand) {
  final maskable512 = _readIcon(root, brand['BRAND_ADMIN_ICON_MASKABLE_512']);
  final maskable192 = _readIcon(root, brand['BRAND_ADMIN_ICON_MASKABLE_192']);
  return [
    // The full-bleed sources are copied byte for byte: the manifest and the
    // apple-touch-icon link point at them.
    BinaryOutput(
      '$_webDirectory/icons/Icon-maskable-512.png',
      _readBytes(root, brand['BRAND_ADMIN_ICON_MASKABLE_512']),
    ),
    BinaryOutput(
      '$_webDirectory/icons/Icon-maskable-192.png',
      _readBytes(root, brand['BRAND_ADMIN_ICON_MASKABLE_192']),
    ),
    PngOutput('$_webDirectory/icons/Icon-512.png', roundCorners(maskable512)),
    PngOutput('$_webDirectory/icons/Icon-192.png', roundCorners(maskable192)),
    PngOutput(
      '$_webDirectory/favicon.png',
      roundCorners(resizeBox(maskable512, 32)),
    ),
  ];
}

List<int> _readBytes(Directory root, String path) =>
    File('${root.path}/$path').readAsBytesSync();

RgbaImage _readIcon(Directory root, String path) {
  final image = readPng('${root.path}/$path');
  if (image == null) {
    throw ConfigException('$path is not an 8-bit RGBA PNG file.');
  }
  return image;
}

String _htmlEscape(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
