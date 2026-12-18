import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

/// The placeholder of the app name in a permission text.
const _namePlaceholder = '{appName}';

/// The order of the keys is the order of the lines in `InfoPlist.strings`.
const _permissionKeys = [
  'NSCameraUsageDescription',
  'NSPhotoLibraryUsageDescription',
];

/// The permission prompts per language. `en` is also the base text of
/// `Info.plist`. The confirmed texts name no app ("the app"); a text may still
/// use `{appName}`, which takes the name from the brand file.
const _texts = <String, Map<String, String>>{
  'en': {
    'NSCameraUsageDescription':
        'The app uses the camera only to take a photo for your profile. '
        'Nothing is recorded or stored.',
    'NSPhotoLibraryUsageDescription':
        'The app lets you choose a photo from your library for your profile. '
        'Only the photo you choose is uploaded.',
  },
  'kk': {
    'NSCameraUsageDescription':
        'Қолданба камераны тек профиліңізге фото түсіру үшін ғана '
        'пайдаланады. Ештеңе жазылмайды және сақталмайды.',
    'NSPhotoLibraryUsageDescription':
        'Қолданба профиліңіз үшін кітапханаңыздан фото таңдауға мүмкіндік '
        'береді. Тек өзіңіз таңдаған фото жүктеледі.',
  },
  'ru': {
    'NSCameraUsageDescription':
        'Приложение использует камеру только чтобы сделать фото для вашего '
        'профиля. Ничего не записывается и не сохраняется.',
    'NSPhotoLibraryUsageDescription':
        'Приложение позволяет выбрать фото из вашей библиотеки для профиля. '
        'Загружается только выбранное вами фото.',
  },
};

const _infoPlistPath = 'apps/client_app/ios/Runner/Info.plist';

String _text(String language, String key, String appName) {
  final template = _texts[language]?[key];
  if (template == null) {
    throw ConfigException('No $language permission text for $key.');
  }
  return template.replaceAll(_namePlaceholder, appName);
}

String _stringsLine(String language, String key, String appName) =>
    '"$key" = "${_stringsEscape(_text(language, key, appName))}";';

/// Writes the permission prompts: the base texts in `Info.plist` (patched in
/// place) and one `InfoPlist.strings` per language.
List<Output> iosPermissionOutputs(Directory root, List<BrandFile> brands) {
  final appName = brands.firstWhere(
    (brand) => brand.flavor == sharedFlavor,
  )['BRAND_APP_NAME'];
  var plist = readSource(root, _infoPlistPath);
  for (final key in _permissionKeys) {
    plist = patch(
      plist,
      RegExp('(<key>$key</key>\\s*<string>)[^<]*(</string>)'),
      (match) =>
          '${match.group(1)}${_xmlEscape(_text('en', key, appName))}'
          '${match.group(2)}',
      path: _infoPlistPath,
      what: 'the $key entry',
    );
  }
  return [
    TextOutput(_infoPlistPath, plist),
    for (final language in _texts.keys)
      TextOutput(
        'apps/client_app/ios/Runner/$language.lproj/InfoPlist.strings',
        _stringsFile(language, appName),
      ),
  ];
}

String _stringsFile(String language, String appName) {
  final lines = [
    for (final key in _permissionKeys) _stringsLine(language, key, appName),
  ];
  return '${lines.join('\n')}\n';
}

String _xmlEscape(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

String _stringsEscape(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
