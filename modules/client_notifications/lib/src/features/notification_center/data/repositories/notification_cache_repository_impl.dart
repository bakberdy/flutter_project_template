import 'dart:convert';

import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The first page on the device's [LocalStorage], one key per user id. An
/// unreadable value reads as no list; a storage error is a failure.
@Singleton(as: NotificationCacheRepository)
class NotificationCacheRepositoryImpl implements NotificationCacheRepository {
  NotificationCacheRepositoryImpl(this._storage);

  static const keyPrefix = 'notification_center_';

  final LocalStorage _storage;

  @override
  FutureEither<List<AppNotification>?> read(String userId) =>
      _guard('read', () async {
        final raw = await _storage.read(key: '$keyPrefix$userId');
        return raw == null ? null : _parse(raw);
      });

  @override
  FutureEither<Unit> write(String userId, List<AppNotification> items) =>
      _guard('write', () async {
        await _storage.write(
          key: '$keyPrefix$userId',
          value: jsonEncode([
            for (final item in items)
              NotificationModel.fromEntity(item).toJson(),
          ]),
        );
        return unit;
      });

  @override
  FutureEither<Unit> clear(String userId) => _guard('clear', () async {
    await _storage.delete(key: '$keyPrefix$userId');
    return unit;
  });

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

  List<AppNotification>? _parse(String raw) {
    try {
      final list = jsonDecode(raw);
      if (list is! List) return null;
      return [
        for (final entry in list)
          if (entry is Map<String, dynamic>) NotificationModel.fromJson(entry),
      ];
    } on Object {
      return null;
    }
  }
}
