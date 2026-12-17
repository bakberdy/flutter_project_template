import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/validation/check_arb_completeness.dart';

void main() {
  late Directory workspace;

  setUp(() {
    workspace = Directory.systemTemp.createTempSync('check_arb_completeness_');
  });

  tearDown(() {
    if (workspace.existsSync()) workspace.deleteSync(recursive: true);
  });

  void package(String path, {String arbDir = 'lib/l10n'}) {
    File('${workspace.path}/$path/l10n.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('arb-dir: $arbDir\ntemplate-arb-file: x_en.arb\n');
  }

  void arb(String path, String language, Map<String, Object> messages) {
    File('${workspace.path}/$path/lib/l10n/x_$language.arb')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(messages));
  }

  void complete(String path) {
    package(path);
    arb(path, 'en', {
      'a': 'Save',
      '@a': {'description': 'Save button'},
    });
    arb(path, 'ru', {'a': 'Сохранить'});
    arb(path, 'kk', {'a': 'Сақтау'});
  }

  test('a complete workspace has no violations', () {
    complete('modules/client_x');
    complete('apps/client_app');
    expect(arbViolations(workspace), isEmpty);
  });

  test('a key missing in kk is reported', () {
    complete('modules/client_x');
    arb('modules/client_x', 'kk', {'b': 'Б'});
    expect(keyViolations(workspace), [
      'modules/client_x: kk lacks "a"',
      'modules/client_x: kk has "b", which en does not',
    ]);
  });

  test('a missing ru file is reported', () {
    package('modules/client_x');
    arb('modules/client_x', 'en', {'a': 'Save'});
    arb('modules/client_x', 'kk', {'a': 'Сақтау'});
    expect(keyViolations(workspace), ['modules/client_x: no ru ARB file']);
  });

  test('a package without l10n.yaml is not scanned', () {
    arb('modules/no_l10n', 'en', {'a': 'Save'});
    expect(arbViolations(workspace), isEmpty);
  });

  test('a banned word in a message is reported in every language', () {
    complete('modules/client_x');
    arb('modules/client_x', 'en', {'a': 'Checked'});
    arb('modules/client_x', 'ru', {'a': 'Проверено'});
    arb('modules/client_x', 'kk', {'a': 'Қауіпсіз'});
    expect(bannedWordViolations(workspace), hasLength(3));
  });

  test('a banned word form is reported', () {
    complete('modules/client_x');
    arb('modules/client_x', 'ru', {'a': 'Это безопасное место'});
    expect(bannedWordViolations(workspace), hasLength(1));
  });

  test('a banned word in a description is allowed', () {
    complete('modules/client_x');
    arb('modules/client_x', 'en', {
      'a': 'Save',
      '@a': {'description': 'Must not say safe, verified or checked.'},
    });
    expect(arbViolations(workspace), isEmpty);
  });

  test('the repository ARB files are complete and compliant', () {
    var root = Directory.current.absolute;
    while (!File('${root.path}/tool/validation/check_arb_completeness.dart')
        .existsSync()) {
      root = root.parent;
    }
    expect(arbViolations(root), isEmpty);
  });
}
