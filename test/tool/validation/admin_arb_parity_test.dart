import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';

/// The Web Admin ships complete in Kazakh (BRQ-13 NFR-10, Story 209.1):
/// - every admin ARB group (`apps/admin_app` and every `modules/admin_*`) has
///   ru, kk and en files with the same keys;
/// - a message has the same parameters in all three languages;
/// - no kk text is left in English (a short allow-list of product terms and
///   technical tokens is kept below);
/// - no text uses the words banned by project rule 4.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test('every admin ARB group has the same keys in ru, kk and en', () {
    expect(keyViolations(workspace), isEmpty);
  });

  test('a message has the same parameters in ru, kk and en', () {
    expect(parameterViolations(workspace), isEmpty);
  });

  test('no kk text is left in English', () {
    expect(untranslatedViolations(workspace), isEmpty);
  });

  test('no admin text uses a banned word', () {
    expect(bannedWordViolations(workspace), isEmpty);
  });

  group('fixtures', () {
    late Directory fixture;

    setUp(() {
      fixture = Directory.systemTemp.createTempSync('admin_arb_parity_');
    });

    tearDown(() => fixture.deleteSync(recursive: true));

    void write(String name, Map<String, Object> messages) {
      final dir = Directory('${fixture.path}/modules/admin_x/lib/l10n')
        ..createSync(recursive: true);
      File('${dir.path}/$name').writeAsStringSync(jsonEncode(messages));
    }

    test('a key missing in kk is reported', () {
      write('admin_x_en.arb', {'a': 'A', 'b': 'B'});
      write('admin_x_ru.arb', {'a': 'А', 'b': 'Б'});
      write('admin_x_kk.arb', {'a': 'А'});
      expect(keyViolations(fixture), hasLength(1));
    });

    test('a parameter missing in ru is reported', () {
      write('admin_x_en.arb', {'a': 'Hi {name}'});
      write('admin_x_ru.arb', {'a': 'Привет'});
      write('admin_x_kk.arb', {'a': 'Сәлем {name}'});
      expect(parameterViolations(fixture), hasLength(1));
    });

    test('plural forms do not count as parameters', () {
      write('admin_x_en.arb', {
        'a': '{n, plural, one{{n} day} other{{n} days}}',
      });
      write('admin_x_ru.arb', {
        'a': '{n, plural, one{{n} день} few{{n} дня} other{{n} дней}}',
      });
      write('admin_x_kk.arb', {'a': '{n} күн'});
      expect(parameterViolations(fixture), isEmpty);
    });

    test('an English kk text is reported', () {
      write('admin_x_en.arb', {'a': 'Save the draft'});
      write('admin_x_ru.arb', {'a': 'Сохранить черновик'});
      write('admin_x_kk.arb', {'a': 'Save the draft'});
      expect(untranslatedViolations(fixture), hasLength(1));
    });

    test('a banned word is reported in every language', () {
      write('admin_x_en.arb', {'a': 'Checked'});
      write('admin_x_ru.arb', {'a': 'Проверено'});
      write('admin_x_kk.arb', {'a': 'Қауіпсіз'});
      expect(bannedWordViolations(fixture), hasLength(3));
    });
  });
}

/// Kazakh texts that stay in Latin letters on purpose: names of platforms and
/// the BRQ-06 metric names, which staff use in English in every language.
const _keptEnglishKeys = <String>{
  'analyticsPlatformIos',
  'analyticsPlatformAndroid',
  'appPlatformIos',
  'appPlatformAndroid',
  'metricsWeeklyTitle',
  'metricsColumnAttendanceRate',
  'metricsColumnFillRate',
  'legalTextBodyHelper',
  'placeFormLanguageRu',
  'placeFormLanguageKk',
  'placeFormLanguageEn',
  'profileSignInSms',
  'profileSignInApple',
  'profileSignInGoogle',
};

final _banned = <String, List<RegExp>>{
  'en': [RegExp(r'\b(checked|safe|safely|safety)\b', caseSensitive: false)],
  'ru': [RegExp('(проверен|безопасн)', caseSensitive: false)],
  'kk': [RegExp('(тексерілген|тексерілді|қауіпсіз)', caseSensitive: false)],
};

/// `group path -> language -> messages`, for the admin packages only.
Map<String, Map<String, Map<String, String>>> _groups(Directory workspace) {
  final result = <String, Map<String, Map<String, String>>>{};
  final roots = <Directory>[
    Directory('${workspace.path}/apps/admin_app'),
    ...Directory('${workspace.path}/modules').existsSync()
        ? Directory('${workspace.path}/modules')
              .listSync()
              .whereType<Directory>()
              .where((d) => d.path.split('/').last.startsWith('admin_'))
        : const <Directory>[],
  ];
  final name = RegExp(r'^(.*)_(ru|kk|en)\.arb$');
  for (final root in roots) {
    final l10n = Directory('${root.path}/lib/l10n');
    if (!l10n.existsSync()) continue;
    for (final file in l10n.listSync().whereType<File>()) {
      final match = name.firstMatch(file.path.split('/').last);
      if (match == null) continue;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final messages = <String, String>{
        for (final entry in json.entries)
          if (!entry.key.startsWith('@')) entry.key: entry.value as String,
      };
      final group = '${root.path.split('/').last}/${match.group(1)}';
      final language = match.group(2);
      (result[group] ??= {})[language ?? ''] = messages;
    }
  }
  return result;
}

/// The names of a message's parameters; the ICU keywords and the plural
/// branches (`one{`, `other{`) are not parameters.
Set<String> _parameters(String message) {
  const keywords = {
    'plural',
    'select',
    'one',
    'few',
    'many',
    'other',
    'zero',
    'two',
  };
  final names = <String>{};
  for (final match in RegExp(r'\{(\w+)\s*[,}]').allMatches(message)) {
    final name = match.group(1);
    if (name != null &&
        !keywords.contains(name) &&
        !RegExp(r'^=\d+$').hasMatch(name)) {
      names.add(name);
    }
  }
  return names;
}

List<String> keyViolations(Directory workspace) {
  final violations = <String>[];
  _groups(workspace).forEach((group, languages) {
    for (final language in ['ru', 'kk', 'en']) {
      if (!languages.containsKey(language)) {
        violations.add('$group: no $language file');
      }
    }
    final all = {for (final m in languages.values) ...m.keys};
    languages.forEach((language, messages) {
      for (final key in all.difference(messages.keys.toSet())) {
        violations.add('$group: $language lacks $key');
      }
    });
  });
  return violations;
}

List<String> parameterViolations(Directory workspace) {
  final violations = <String>[];
  _groups(workspace).forEach((group, languages) {
    final en = languages['en'] ?? const <String, String>{};
    for (final language in ['ru', 'kk']) {
      final other = languages[language] ?? const <String, String>{};
      for (final entry in en.entries) {
        final text = other[entry.key];
        if (text == null) continue;
        if (_parameters(entry.value).difference(_parameters(text)).isNotEmpty) {
          violations.add('$group: $language ${entry.key} drops a parameter');
        }
      }
    }
  });
  return violations;
}

List<String> untranslatedViolations(Directory workspace) {
  final violations = <String>[];
  _groups(workspace).forEach((group, languages) {
    final en = languages['en'] ?? const <String, String>{};
    final kk = languages['kk'] ?? const <String, String>{};
    for (final entry in kk.entries) {
      if (_keptEnglishKeys.contains(entry.key)) continue;
      // Text outside the parameters and punctuation, in letters.
      final words = entry.value
          .replaceAll(RegExp(r'\{[^{}]*\}'), '')
          .replaceAll(RegExp('[^A-Za-zА-Яа-яЁёӘәҒғҚқҢңӨөҰұҮүҺһІі ]'), '');
      final hasKazakh = RegExp('[А-Яа-яЁёӘәҒғҚқҢңӨөҰұҮүҺһІі]').hasMatch(words);
      final hasLatin = RegExp('[A-Za-z]{3}').hasMatch(words);
      if (hasLatin && !hasKazakh && entry.value == en[entry.key]) {
        violations.add('$group: kk ${entry.key} is English');
      }
    }
  });
  return violations;
}

List<String> bannedWordViolations(Directory workspace) {
  final violations = <String>[];
  _groups(workspace).forEach((group, languages) {
    languages.forEach((language, messages) {
      for (final entry in messages.entries) {
        final banned = _banned[language];
        if (banned != null && banned.any((p) => p.hasMatch(entry.value))) {
          violations.add('$group: $language ${entry.key} uses a banned word');
        }
      }
    });
  });
  return violations;
}

Future<Directory> _workspaceRoot() async {
  final config = await Isolate.packageConfig;
  var dir = config == null
      ? Directory.current.absolute
      : File.fromUri(config).parent;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(
          '^workspace:',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('No workspace root above ${Directory.current.path}');
    }
    dir = parent;
  }
}
