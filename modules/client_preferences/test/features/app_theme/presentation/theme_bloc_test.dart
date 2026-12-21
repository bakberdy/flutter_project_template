import 'dart:async';

import 'package:client_preferences/src/features/app_theme/domain/usecases/load_user_theme_use_case.dart';
import 'package:client_preferences/src/features/app_theme/domain/usecases/resolve_applied_theme_use_case.dart';
import 'package:client_preferences/src/features/app_theme/domain/usecases/set_user_theme_use_case.dart';
import 'package:client_preferences/src/features/app_theme/presentation/blocs/theme/theme_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockLoad extends Mock implements LoadUserThemeUseCase {}

class _MockSet extends Mock implements SetUserThemeUseCase {}

void main() {
  late _MockLoad load;
  late _MockSet set;
  late ThemeBloc bloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetUserThemeUseCaseParams(theme: UserTheme.system),
    );
  });

  setUp(() {
    load = _MockLoad();
    set = _MockSet();
    when(() => load(any()))
        .thenAnswer((_) async => const Right(UserTheme.dark));
    bloc = ThemeBloc(load, set, const ResolveAppliedThemeUseCase());
  });

  tearDown(() => bloc.close());

  test('the chosen theme row is disabled, the others enabled', () async {
    bloc.add(const ThemeEvent.started(UserTheme.light));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.themeButtons, {
      UserTheme.system: ButtonStatus.enabled,
      UserTheme.light: ButtonStatus.enabled,
      UserTheme.dark: ButtonStatus.disabled,
    });
  });

  test('while a theme is stored its row loads and the others are '
      'disabled', () async {
    bloc.add(const ThemeEvent.started(UserTheme.light));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    final storing = Completer<Either<Failure, void>>();
    when(() => set(any())).thenAnswer((_) => storing.future);

    bloc.add(const ThemeEvent.modeChanged(UserTheme.light));
    await pumpEventQueue();

    expect(bloc.state.themeButtons, {
      UserTheme.system: ButtonStatus.disabled,
      UserTheme.light: ButtonStatus.loading,
      UserTheme.dark: ButtonStatus.disabled,
    });

    storing.complete(const Right(null));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.themeButtons, {
      UserTheme.system: ButtonStatus.enabled,
      UserTheme.light: ButtonStatus.disabled,
      UserTheme.dark: ButtonStatus.enabled,
    });
  });

  test('a theme that is not stored leaves the rows usable', () async {
    bloc.add(const ThemeEvent.started(UserTheme.light));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    when(() => set(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    bloc.add(const ThemeEvent.modeChanged(UserTheme.light));
    await bloc.stream.firstWhere((s) => s.status.isError);

    // The pressed row stops loading and stays the chosen one; the others
    // can be pressed again.
    expect(bloc.state.themeButtons, {
      UserTheme.system: ButtonStatus.enabled,
      UserTheme.light: ButtonStatus.disabled,
      UserTheme.dark: ButtonStatus.enabled,
    });
  });
}
