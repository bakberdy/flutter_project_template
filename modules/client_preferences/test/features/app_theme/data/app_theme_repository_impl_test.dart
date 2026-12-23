import 'package:client_preferences/src/common/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/app_theme/data/repositories/app_theme_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocal extends Mock implements UserPreferencesLocalDataSource {}

void main() {
  late _MockLocal local;
  late AppThemeRepositoryImpl repository;

  setUp(() {
    local = _MockLocal();
    repository = AppThemeRepositoryImpl(local);
  });

  test('a saved theme this version does not know counts as none', () async {
    when(
      () => local.getUserPreference(key: any(named: 'key')),
    ).thenAnswer((_) async => 'sepia');

    final result = await repository.getTheme();

    expect(result.isRight(), isTrue);
    expect(result.toOption().toNullable(), isNull);
  });

  test('an error of the storage is a failure', () async {
    when(
      () => local.getUserPreference(key: any(named: 'key')),
    ).thenThrow(StateError('broken'));

    final result = await repository.getTheme();

    expect(result.swap().toOption().toNullable(), isA<UnknownFailure>());
  });
}
