import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The iOS permission texts exist in every language of the app (BRQ-06,
/// BRQ-14): each `NS*UsageDescription` key of `Info.plist` is translated in
/// `<lang>.lproj/InfoPlist.strings`, and the languages are declared.
void main() {
  final ios = _iosRunner();
  const languages = ['en', 'ru', 'kk'];
  const banned = ['проверено', 'безопасно', 'checked'];
  final plist = File('${ios.path}/Info.plist').readAsStringSync();
  final keys = RegExp(
    r'<key>(NS\w+UsageDescription)</key>',
  ).allMatches(plist).map((m) => m[1] ?? '').toList();

  test('Info.plist declares usage descriptions', () {
    expect(keys, isNotEmpty);
  });

  for (final language in languages) {
    group(language, () {
      final strings = File(
        '${ios.path}/$language.lproj/InfoPlist.strings',
      ).readAsStringSync();

      test('translates every usage description', () {
        for (final key in keys) {
          expect(strings, contains('"$key" = "'), reason: key);
        }
      });

      test('avoids the banned words', () {
        for (final word in banned) {
          expect(strings.toLowerCase(), isNot(contains(word)));
        }
      });

      test('is declared in Info.plist and the Runner project', () {
        expect(plist, contains('<string>$language</string>'));
        expect(
          File('${ios.parent.path}/Runner.xcodeproj/project.pbxproj')
              .readAsStringSync(),
          contains('path = $language.lproj/InfoPlist.strings'),
        );
      });
    });
  }
}

/// `ios/Runner` of this package, whether the test runs from the package
/// folder or from the repository root (`tool/scripts/run_all_tests.sh`).
Directory _iosRunner() {
  for (final root in ['.', 'apps/client_app']) {
    final runner = Directory('$root/ios/Runner');
    if (File('${runner.path}/Info.plist').existsSync()) return runner;
  }
  throw StateError(
    'ios/Runner/Info.plist not found from ${Directory.current.path}',
  );
}
