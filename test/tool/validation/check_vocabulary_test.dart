import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/validation/check_vocabulary.dart';

void main() {
  late Directory repository;

  setUp(() {
    repository = Directory.systemTemp.createTempSync('check_vocabulary_');
  });

  tearDown(() => repository.deleteSync(recursive: true));

  void write(String path, String contents) {
    File('${repository.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(contents);
  }

  test('accepts the vocabulary', () {
    write(
      'modules/client_x/lib/src/features/a/domain/repositories/a_repository.dart',
      'abstract interface class ARepository {}\n',
    );
    write(
      'modules/client_x/lib/src/features/a/presentation/blocs/a_bloc.dart',
      'final class ABloc {}\nclass AState {}\n',
    );

    expect(vocabularyViolations(repository), isEmpty);
  });

  test('reports each forbidden folder name under lib/', () {
    for (final folder in forbiddenFolders) {
      write(
        'modules/client_x/lib/src/common/domain/$folder/a.dart',
        'class A {}\n',
      );
    }

    expect(vocabularyViolations(repository), [
      for (final folder in forbiddenFolders.toList()..sort())
        'modules/client_x/lib/src/common/domain/$folder: folder "$folder" is not in the vocabulary',
    ]);
  });

  test('reports each forbidden class-name suffix', () {
    for (final suffix in forbiddenSuffixes) {
      write(
        'apps/client_app/lib/src/a${suffix.toLowerCase()}.dart',
        'abstract interface class My$suffix {}\n',
      );
    }

    final violations = vocabularyViolations(repository);
    expect(violations, hasLength(forbiddenSuffixes.length));
    for (final suffix in forbiddenSuffixes) {
      expect(
        violations,
        contains(
          'apps/client_app/lib/src/a${suffix.toLowerCase()}.dart: '
          'class "My$suffix" ends in "$suffix"',
        ),
      );
    }
  });

  test('allows the names the specification leaves out of scope', () {
    write(
      'apps/client_app/lib/src/gate.dart',
      'class AppVersionGate {}\nclass SupportedLocaleResolver {}\n'
          'class ClientRootRouteResolver {}\n',
    );

    expect(vocabularyViolations(repository), isEmpty);
  });

  test('does not flag a name that is only the suffix or a longer word', () {
    write(
      'apps/client_app/lib/src/a.dart',
      'class Service {}\nclass Restore {}\nclass Hooked {}\n',
    );

    expect(vocabularyViolations(repository), isEmpty);
  });

  test('skips generated files, core, design_system and test folders', () {
    write(
      'modules/client_x/lib/src/a.g.dart',
      'class XHolder {}\n',
    );
    write(
      'modules/client_x/lib/gen/a.dart',
      'class XHolder {}\n',
    );
    write('modules/core/lib/storage/a.dart', 'class LocalStore {}\n');
    write('modules/design_system/lib/services/a.dart', 'class A {}\n');
    write('modules/client_x/test/services/a_test.dart', 'class XHolder {}\n');

    expect(vocabularyViolations(repository), isEmpty);
  });
}
