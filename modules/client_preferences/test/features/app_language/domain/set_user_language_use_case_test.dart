import 'package:client_preferences/src/features/app_language/domain/repositories/app_language_repository.dart';
import 'package:client_preferences/src/features/app_language/domain/repositories/selected_language_repository.dart';
import 'package:client_preferences/src/features/app_language/domain/usecases/set_user_language_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepository extends Mock implements AppLanguageRepository {}

class _MockSelectedLanguage extends Mock
    implements SelectedLanguageRepository {}

void main() {
  late _MockRepository repository;
  late _MockSelectedLanguage holder;
  late SetUserLanguageUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    holder = _MockSelectedLanguage();
    useCase = SetUserLanguageUseCase(repository, holder);
    when(
      () => repository.setLanguage(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  test('a supported code is stored and held', () async {
    final result = await useCase(
      const SetUserLanguageUseCaseParams(languageCode: 'kk'),
    );

    expect(result.isRight(), isTrue);
    verify(() => repository.setLanguage(UserLanguage.kk)).called(1);
    verify(() => holder.hold(UserLanguage.kk)).called(1);
  });

  test('no code stores "system default"', () async {
    await useCase(const SetUserLanguageUseCaseParams(languageCode: null));

    verify(() => repository.setLanguage(null)).called(1);
    verify(() => holder.hold(null)).called(1);
  });

  test('an unsupported code stores nothing and fails', () async {
    final result = await useCase(
      const SetUserLanguageUseCaseParams(languageCode: 'de'),
    );

    expect(result.isLeft(), isTrue);
    verifyNever(() => repository.setLanguage(any()));
    verifyNever(() => holder.hold(any()));
  });

  test('a choice that is not stored is not held', () async {
    when(() => repository.setLanguage(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    final result = await useCase(
      const SetUserLanguageUseCaseParams(languageCode: 'en'),
    );

    expect(result.isLeft(), isTrue);
    verifyNever(() => holder.hold(any()));
  });
}
