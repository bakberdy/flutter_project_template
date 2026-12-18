// The words of the profile screens: no text uses "verified", "safe" or
// "checked". Read from the ARB sources of the screens in this area (own
// profile, editor, photos) in ru, kk and en, so a new text cannot slip in.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../../support/package_file.dart';

const _prefixes = ['own', 'profileEditor', 'profileEdit', 'photo'];

final _forbidden = {
  'en': RegExp('verif|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|проверк|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

Map<String, String> _texts(String language) {
  final json = jsonDecode(
    clientProfileFile('lib/l10n/client_profile_$language.arb')
        .readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final entry in json.entries)
      if (!entry.key.startsWith('@') &&
          entry.value is String &&
          _prefixes.any(entry.key.startsWith))
        entry.key: '${entry.value}',
  };
}

void main() {
  for (final language in const ['en', 'ru', 'kk']) {
    test('no forbidden word in the profile texts in $language', () {
      final texts = _texts(language);
      final forbidden = _forbidden[language];
      expect(texts, isNotEmpty);
      expect(forbidden, isNotNull);
      for (final entry in texts.entries) {
        expect(
          forbidden?.hasMatch(entry.value),
          isFalse,
          reason: '${entry.key}: "${entry.value}"',
        );
      }
    });
  }

  test('every text exists in all three languages', () {
    final en = _texts('en').keys.toSet();
    expect(_texts('ru').keys.toSet(), en);
    expect(_texts('kk').keys.toSet(), en);
  });
}
