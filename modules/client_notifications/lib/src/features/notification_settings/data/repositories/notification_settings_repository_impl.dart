import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_remote_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: NotificationSettingsRepository)
class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  NotificationSettingsRepositoryImpl(this._remote);

  final NotificationSettingsRemoteDataSource _remote;

  @override
  FutureEither<List<NotificationSetting>> load() =>
      _run('load', () async => _items(await _remote.get()));

  @override
  FutureEither<List<NotificationSetting>> update({
    required String key,
    required bool enabled,
  }) => _run(
    'update',
    () async => _items(
      await _remote.update({
        'changes': [
          {'type': key, 'enabled': enabled},
        ],
      }),
    ),
  );

  /// A row without a type is dropped.
  static List<NotificationSetting> _items(DataMap json) => [
    for (final raw
        in (json['items'] as List? ?? const [])
            .whereType<Map<String, dynamic>>())
      if (raw['type'] case final String key)
        NotificationSetting(
          key: key,
          enabled: raw['enabled'] as bool? ?? true,
          canDisable: raw['can_disable'] as bool? ?? false,
        ),
  ];

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Exception catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.$operation'));
    }
  }
}
