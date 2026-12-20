import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/app_theme/domain/repositories/app_theme_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: AppThemeRepository)
class AppThemeRepositoryImpl implements AppThemeRepository {
  AppThemeRepositoryImpl(this._localDataSource);

  final UserPreferencesLocalDataSource _localDataSource;

  @override
  FutureEither<UserTheme?> getTheme() async {
    try {
      final value = await _localDataSource.getUserPreference(
        key: ClientPreferencesConstants.themeModeStorageKey,
      );
      return Right(value == null ? null : UserTheme.values.byName(value));
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.getTheme'));
    }
  }

  @override
  FutureEither<void> setTheme(UserTheme theme) async {
    try {
      await _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.themeModeStorageKey,
        value: theme.name,
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.setTheme'));
    }
  }
}
