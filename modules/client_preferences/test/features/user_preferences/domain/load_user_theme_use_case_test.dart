import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_theme_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_user_theme_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_theme_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockGet extends Mock implements GetUserThemeUseCase {}

class _MockSet extends Mock implements SetUserThemeUseCase {}

void main() {
  late _MockGet get;
  late _MockSet set;
  late LoadUserThemeUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetUserThemeUseCaseParams(theme: UserTheme.system),
    );
  });

  setUp(() {
    get = _MockGet();
    set = _MockSet();
    useCase = LoadUserThemeUseCase(get, set);
    when(() => set(any())).thenAnswer((_) async => const Right(null));
  });

  test('returns the stored theme and stores nothing', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Right<Failure, UserTheme>(UserTheme.dark));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.dark),
    );
    verifyNever(() => set(any()));
  });

  test('without a stored theme, stores and returns the system theme', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(null));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.system),
    );
    final params =
        verify(() => set(captureAny())).captured.single
            as SetUserThemeUseCaseParams;
    expect(params.theme, UserTheme.system);
  });

  test('a failure to store the default does not fail the load', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(null));
    when(
      () => set(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, UserTheme>(UserTheme.system),
    );
  });

  test('a read failure is returned and nothing is stored', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => get(any())).thenAnswer((_) async => const Left(failure));

    expect(
      await useCase(const NoParams()),
      const Left<Failure, UserTheme>(failure),
    );
    verifyNever(() => set(any()));
  });
}
