import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/models/notification_setting_model/notification_setting_model.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: NotificationSettingsRepository)
class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  NotificationSettingsRepositoryImpl(this._dataSource);

  final NotificationSettingsDataSource _dataSource;

  @override
  FutureEither<List<NotificationSetting>> load() =>
      _run('load', () async => _items(await _dataSource.settings()));

  @override
  FutureEither<List<NotificationSetting>> update({
    required NotificationKind kind,
    required bool enabled,
  }) => _run(
    'update',
    () async =>
        _items(await _dataSource.update(kind: kind.key, enabled: enabled)),
  );

  /// A kind the app does not know is dropped.
  static List<NotificationSetting> _items(
    List<NotificationSettingModel> models,
  ) => [
    for (final model in models)
      if (model.isKnownKind) model,
  ];

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // An answer the data source could not read is an error, not an
      // exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
