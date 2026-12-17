import 'package:client_notifications/src/features/notification_center/data/datasources/notification_remote_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/mappers/notification_mapper.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remote);

  static const _pageSize = 50;

  /// The center keeps 30 days; a runaway server answer stops here.
  static const _maxPages = 10;

  final NotificationRemoteDataSource _remote;

  @override
  FutureEither<List<AppNotification>> list() => _call('list', () async {
    final items = <AppNotification>[];
    for (var page = 1; page <= _maxPages; page++) {
      final json = await _remote.list(page: page, limit: _pageSize);
      items.addAll(NotificationMapper.page(json));
      if (!NotificationMapper.hasNext(json)) break;
    }
    return items;
  });

  @override
  FutureEither<int> markRead(String notificationId) => _call(
    'markRead',
    () async => _count(await _remote.markRead(notificationId)),
  );

  @override
  FutureEither<int> markAllRead() =>
      _call('markAllRead', () async => _count(await _remote.markAllRead()));

  @override
  FutureEither<int> unreadCount() =>
      _call('unreadCount', () async => _count(await _remote.unreadCount()));

  int _count(DataMap json) => json['unread_count'] as int? ?? 0;

  Future<Either<Failure, T>> _call<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
