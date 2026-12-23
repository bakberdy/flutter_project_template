import 'dart:math';

import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._dataSource);

  /// The number of items in a page.
  static const pageSize = 20;

  final NotificationDataSource _dataSource;

  @override
  FutureEither<NotificationList> page({
    required String languageCode,
    String? cursor,
  }) => _call('page', () async {
    final page = await _dataSource.list(
      languageCode: languageCode,
      limit: pageSize,
      cursor: cursor,
    );
    return NotificationList(
      items: page.items,
      nextCursor: page.nextCursor,
    );
  });

  @override
  FutureEither<int> markRead(String notificationId) =>
      _count('markRead', () => _dataSource.markRead(notificationId));

  @override
  FutureEither<int> markAllRead() =>
      _count('markAllRead', _dataSource.markAllRead);

  @override
  FutureEither<int> unreadCount() =>
      _count('unreadCount', _dataSource.unreadCount);

  /// A negative count is none.
  FutureEither<int> _count(
    String operation,
    Future<int> Function() request,
  ) => _call(operation, () async => max(0, await request()));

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
