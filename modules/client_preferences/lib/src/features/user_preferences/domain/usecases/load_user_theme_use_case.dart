import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_theme_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_theme_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the stored theme. When none is stored yet, the system theme
/// becomes the stored choice and is returned; a failure to store it does
/// not fail the load.
@LazySingleton()
class LoadUserThemeUseCase extends UseCase<UserTheme, NoParams> {
  LoadUserThemeUseCase(this._get, this._set);

  final GetUserThemeUseCase _get;
  final SetUserThemeUseCase _set;

  @override
  FutureEither<UserTheme> call(NoParams params) async {
    final result = await _get(params);
    return result.fold<FutureEither<UserTheme>>(
      (failure) async => Left(failure),
      (
        theme,
      ) async {
        if (theme != null) return Right(theme);
        await _set(const SetUserThemeUseCaseParams(theme: UserTheme.system));
        return const Right(UserTheme.system);
      },
    );
  }
}
