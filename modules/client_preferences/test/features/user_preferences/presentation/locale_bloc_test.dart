import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_language_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_language_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockGet extends Mock implements GetUserLanguageUseCase {}

class _MockSet extends Mock implements SetUserLanguageUseCase {}

List<UserLanguage?> _sent(_MockSet set) => [
  for (final params in verify(() => set(captureAny())).captured)
    (params as SetUserLanguageUseCaseParams).language,
];

void main() {
  late _MockGet get;
  late _MockSet set;
  late LocaleBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SetUserLanguageUseCaseParams(language: null));
  });

  setUp(() {
    get = _MockGet();
    set = _MockSet();
    when(() => set(any())).thenAnswer((_) async => const Right(null));
    bloc = LocaleBloc(get, set);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('with nothing stored the app follows the system language', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(null));

    bloc.add(const LocaleEvent.started(deviceLanguageCode: 'de'));
    await settle();

    expect(bloc.state.languageCode, isNull);
    verifyNever(() => set(any()));
  });

  test('a stored language is used', () async {
    when(() => get(any()))
        .thenAnswer((_) async => const Right(UserLanguage.kk));

    bloc.add(const LocaleEvent.started(deviceLanguageCode: 'ru'));
    await settle();

    expect(bloc.state.languageCode, 'kk');
  });

  test('a manual choice overrides the system language (R11)', () async {
    bloc.add(const LocaleEvent.changed('en'));
    await settle();

    expect(bloc.state.languageCode, 'en');
    expect(_sent(set).single, UserLanguage.en);
  });

  test('"System default" clears the choice', () async {
    bloc.add(const LocaleEvent.changed('en'));
    await settle();

    bloc.add(const LocaleEvent.systemSelected());
    await settle();

    expect(bloc.state.languageCode, isNull);
    expect(_sent(set), [UserLanguage.en, null]);
  });

  group('the language changes only once it is stored (BRQ-14 AC2)', () {
    late Completer<Either<Failure, void>> storing;

    setUp(() {
      storing = Completer<Either<Failure, void>>();
      when(() => set(any())).thenAnswer((_) => storing.future);
    });

    test('a choice is pending until then', () async {
      bloc.add(const LocaleEvent.changed('ru'));
      await settle();

      expect(bloc.state.languageCode, isNull);
      expect(bloc.state.pendingLanguageCode, 'ru');
      expect(bloc.state.status.isLoading, isTrue);

      storing.complete(const Right(null));
      await settle();

      expect(bloc.state.languageCode, 'ru');
      expect(bloc.state.status.isSuccess, isTrue);
    });

    test('a choice that is not stored leaves the language', () async {
      bloc.add(const LocaleEvent.changed('ru'));
      await settle();
      storing.complete(const Left(UnknownFailure(source: 'test')));
      await settle();

      expect(bloc.state.languageCode, isNull);
      expect(bloc.state.status.isError, isTrue);
    });

    test('a read on resume waits for the choice being stored', () async {
      when(() => get(any()))
          .thenAnswer((_) async => const Right(UserLanguage.ru));
      bloc
        ..add(const LocaleEvent.changed('ru'))
        ..add(const LocaleEvent.started(deviceLanguageCode: 'en'));
      await settle();
      verifyNever(() => get(any()));

      storing.complete(const Right(null));
      await settle();

      verify(() => get(any())).called(1);
      expect(bloc.state.languageCode, 'ru');
    });
  });
}
