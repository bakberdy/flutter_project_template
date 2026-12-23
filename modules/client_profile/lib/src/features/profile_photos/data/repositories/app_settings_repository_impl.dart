import 'package:client_profile/src/features/profile_photos/data/datasources/app_settings_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/app_settings_not_opened_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/app_settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AppSettingsRepository)
class AppSettingsRepositoryImpl implements AppSettingsRepository {
  const AppSettingsRepositoryImpl(this._dataSource);

  final AppSettingsDataSource _dataSource;

  @override
  FutureEither<Unit> open() async {
    try {
      await _dataSource.open();
      return const Right(unit);
    } on Object {
      return Left(AppSettingsNotOpenedFailure(source: '$runtimeType.open'));
    }
  }
}
