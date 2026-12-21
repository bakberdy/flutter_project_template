import 'package:client_preferences/src/features/app_theme/domain/repositories/app_theme_repository.dart';
import 'package:client_preferences/src/features/app_theme/domain/usecases/load_user_theme_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepo extends Mock implements AppThemeRepository {}

void main() {
  late _MockRepo repo;
  late LoadUserThemeUseCase useCase;

  setUpAll(() {
    registerFallbackValue(UserTheme.system);
  });

  setUp(() {
    repo = _MockRepo();
    useCase = LoadUserThemeUseCase(repo);
    when(() => repo.setTheme(any())).thenAnswer((_) async => const Right(null));
  });

  test('returns the stored theme and stores nothing', () async {
    when(
      () => repo.getTheme(),
    ).thenAnswer((_) async => const Right<Failure, UserTheme>(UserTheme.dark));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.dark),
    );
    verifyNever(() => repo.setTheme(any()));
  });

  test('without a stored theme, stores and returns the system theme', () async {
    when(() => repo.getTheme()).thenAnswer((_) async => const Right(null));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.system),
    );
    verify(() => repo.setTheme(UserTheme.system)).called(1);
  });

  test('a failure to store the default does not fail the load', () async {
    when(() => repo.getTheme()).thenAnswer((_) async => const Right(null));
    when(
      () => repo.setTheme(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.system),
    );
  });

  test('a read failure is returned and nothing is stored', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => repo.getTheme()).thenAnswer((_) async => const Left(failure));

    expect(
      await useCase(const NoParams()),
      const Left<Failure, UserTheme>(failure),
    );
    verifyNever(() => repo.setTheme(any()));
  });
}
