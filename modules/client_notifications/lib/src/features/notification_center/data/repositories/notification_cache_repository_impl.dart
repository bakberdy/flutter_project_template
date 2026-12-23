import 'package:client_notifications/src/features/notification_center/data/datasources/notification_cache_local_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// An unreadable list reads as no list; a storage error is a failure.
///
/// The copies of older versions are deleted when the container builds the
/// repository and at every [clear].
@Singleton(as: NotificationCacheRepository)
class NotificationCacheRepositoryImpl implements NotificationCacheRepository {
  const NotificationCacheRepositoryImpl(this._local);

  @FactoryMethod(preResolve: true)
  static Future<NotificationCacheRepositoryImpl> create(
    NotificationCacheLocalDataSource local,
  ) async {
    final repository = NotificationCacheRepositoryImpl(local);
    // A copy that cannot be deleted now is tried again at the next start.
    await repository._guard('create', local.clearOldCopies);
    return repository;
  }

  final NotificationCacheLocalDataSource _local;

  @override
  FutureEither<List<AppNotification>?> read(String userId) =>
      _guard('read', () => _local.read(userId));

  @override
  FutureEither<Unit> write(String userId, List<AppNotification> items) =>
      _guard('write', () async {
        await _local.write(userId, [
          for (final item in items) NotificationModel.fromEntity(item),
        ]);
        return unit;
      });

  @override
  FutureEither<Unit> clear() async {
    final old = await _guard('clear', _local.clearOldCopies);
    final kept = await _guard('clear', _local.clear);
    return kept.flatMap((_) => old).map((_) => unit);
  }

  FutureEither<T> _guard<T>(
    String operation,
    Future<T> Function() body,
  ) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
