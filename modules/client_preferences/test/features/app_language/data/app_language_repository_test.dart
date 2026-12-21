import 'package:client_preferences/src/common/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/common/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/app_language/data/datasources/system_app_language_data_source.dart';
import 'package:client_preferences/src/features/app_language/data/repositories/app_language_repository_impl.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockLocal extends Mock implements UserPreferencesLocalDataSource {}

class _MockSync extends Mock implements SettingsDataSource {}

class _MockSystem extends Mock implements SystemAppLanguageDataSource {}

void main() {
  late _MockLocal local;
  late _MockSync sync;
  late _MockSystem system;
  late AppLanguageRepositoryImpl repository;

  /// The device storage as the repository sees it.
  void stubStored({String? language, bool linked = true}) {
    when(
      () => local.getUserPreference(key: 'language_code'),
    ).thenAnswer((_) async => language);
    when(
      () => local.getUserPreference(key: 'system_app_language_linked'),
    ).thenAnswer((_) async => linked ? 'true' : null);
  }

  setUp(() {
    local = _MockLocal();
    sync = _MockSync();
    system = _MockSystem();
    repository = AppLanguageRepositoryImpl(local, sync, system);
    when(() => system.isSupported()).thenAnswer((_) async => false);
    when(() => system.write(any())).thenAnswer((_) async {});
    when(
      () => local.setUserPreference(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => local.removeUserPreference(key: any(named: 'key')),
    ).thenAnswer((_) async {});
    when(() => sync.updateInterfaceLanguage(any())).thenAnswer((_) async {});
  });

  test('a chosen language is stored and sent to the settings', () async {
    final result = await repository.setLanguage(UserLanguage.kk);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(
      () => local.setUserPreference(key: 'language_code', value: 'kk'),
    ).called(1);
    verify(() => sync.updateInterfaceLanguage('kk')).called(1);
  });

  test('"system default" removes the stored language and says so', () async {
    final result = await repository.setLanguage(null);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(() => local.removeUserPreference(key: 'language_code')).called(1);
    verify(() => sync.updateInterfaceLanguage(null)).called(1);
  });

  test('a guest or an offline device keeps the choice on the device', () async {
    when(
      () => sync.updateInterfaceLanguage(any()),
    ).thenAnswer((_) async => throw Exception('offline'));

    final result = await repository.setLanguage(UserLanguage.ru);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(
      () => local.setUserPreference(key: 'language_code', value: 'ru'),
    ).called(1);
  });

  test('without a per-app system language only the device is used', () async {
    stubStored(language: 'kk');

    final result = await repository.setLanguage(UserLanguage.kk);
    final read = await repository.getLanguage();

    expect(result.isRight(), isTrue);
    expect(read, const Right<Failure, UserLanguage?>(UserLanguage.kk));
    verifyNever(() => system.write(any()));
    verifyNever(() => system.read());
  });

  group('with a per-app system language', () {
    setUp(
      () => when(() => system.isSupported()).thenAnswer((_) async => true),
    );

    test('a language chosen in the app goes to the system settings', () async {
      final result = await repository.setLanguage(UserLanguage.en);

      expect(result.isRight(), isTrue);
      verify(() => system.write('en')).called(1);
      // The two are the same from now on: a later read lets the system
      // settings win instead of copying the stored choice over them.
      verify(
        () => local.setUserPreference(
          key: 'system_app_language_linked',
          value: 'true',
        ),
      ).called(1);
    });

    test('a language the system settings refuse is not stored', () async {
      when(() => system.write(any())).thenThrow(Exception('refused'));

      final result = await repository.setLanguage(UserLanguage.en);

      expect(result.isLeft(), isTrue);
      // The requests keep asking for the language still on screen.
      verifyNever(
        () => local.setUserPreference(
          key: 'language_code',
          value: any(named: 'value'),
        ),
      );
      verifyNever(() => sync.updateInterfaceLanguage(any()));
    });

    test(
      '"system default" clears the language in the system settings',
      () async {
        final result = await repository.setLanguage(null);

        expect(result.isRight(), isTrue);
        verify(() => system.write(null)).called(1);
      },
    );

    test(
      'a language changed in the system settings wins and is saved',
      () async {
        stubStored(language: 'ru');
        when(() => system.read()).thenAnswer((_) async => 'kk');

        final result = await repository.getLanguage();
        await Future<void>.delayed(Duration.zero);

        expect(result, const Right<Failure, UserLanguage?>(UserLanguage.kk));
        verify(
          () => local.setUserPreference(key: 'language_code', value: 'kk'),
        ).called(1);
        verify(() => sync.updateInterfaceLanguage('kk')).called(1);
      },
    );

    test(
      'a language cleared in the system settings clears the choice',
      () async {
        stubStored(language: 'ru');
        when(() => system.read()).thenAnswer((_) async => null);

        final result = await repository.getLanguage();
        await Future<void>.delayed(Duration.zero);

        expect(result, const Right<Failure, UserLanguage?>(null));
        verify(() => local.removeUserPreference(key: 'language_code'))
            .called(1);
        verify(() => sync.updateInterfaceLanguage(null)).called(1);
      },
    );

    test('the same language on both sides changes nothing', () async {
      stubStored(language: 'en');
      when(() => system.read()).thenAnswer((_) async => 'en');

      final result = await repository.getLanguage();
      await Future<void>.delayed(Duration.zero);

      expect(result, const Right<Failure, UserLanguage?>(UserLanguage.en));
      verifyNever(() => sync.updateInterfaceLanguage(any()));
      verifyNever(() => system.write(any()));
    });

    test(
      'a choice made before the link goes to the system settings once',
      () async {
        stubStored(language: 'en', linked: false);

        final result = await repository.getLanguage();

        expect(result, const Right<Failure, UserLanguage?>(UserLanguage.en));
        verify(() => system.write('en')).called(1);
        verify(
          () => local.setUserPreference(
            key: 'system_app_language_linked',
            value: 'true',
          ),
        ).called(1);
        verifyNever(() => system.read());
      },
    );

    test('with no earlier choice the system settings are used', () async {
      stubStored(linked: false);
      when(() => system.read()).thenAnswer((_) async => 'kk');

      final result = await repository.getLanguage();

      expect(result, const Right<Failure, UserLanguage?>(UserLanguage.kk));
      verifyNever(() => system.write(any()));
    });
  });
}
