import 'dart:convert';

import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The first page in the [SecureStorage], one key per user id: the titles and
/// messages are personal data. An unreadable value reads as no list; a storage
/// error is a failure.
///
/// Older versions kept the list in the [LocalStorage]. That copy is only
/// deleted, never read: when the container builds the repository and at every
/// [clear].
@Singleton(as: NotificationCacheRepository)
class NotificationCacheRepositoryImpl implements NotificationCacheRepository {
  NotificationCacheRepositoryImpl(this._storage, this._oldStorage);

  @FactoryMethod(preResolve: true)
  static Future<NotificationCacheRepositoryImpl> create(
    SecureStorage storage,
    LocalStorage oldStorage,
  ) async {
    final repository = NotificationCacheRepositoryImpl(storage, oldStorage);
    // A copy that cannot be deleted now is tried again at the next start.
    await repository._guard('create', repository._deleteOldCopies);
    return repository;
  }

  static const _keyPrefix = 'notification_center_';

  final SecureStorage _storage;
  final LocalStorage _oldStorage;

  @override
  FutureEither<List<AppNotification>?> read(String userId) =>
      _guard('read', () async {
        final raw = await _storage.read(key: '$_keyPrefix$userId');
        return raw == null ? null : _parse(raw);
      });

  @override
  FutureEither<Unit> write(String userId, List<AppNotification> items) =>
      _guard('write', () async {
        await _storage.write(
          key: '$_keyPrefix$userId',
          value: jsonEncode([
            for (final item in items)
              NotificationModel.fromEntity(item).toJson(),
          ]),
        );
        return unit;
      });

  @override
  FutureEither<Unit> clear() async {
    final old = await _guard('clear', _deleteOldCopies);
    final kept = await _guard('clear', () async {
      for (final key in (await _storage.readAll()).keys.toList()) {
        if (key.startsWith(_keyPrefix)) await _storage.delete(key: key);
      }
      return unit;
    });
    return kept.flatMap((_) => old);
  }

  Future<Unit> _deleteOldCopies() async {
    for (final key in (await _oldStorage.readAll()).keys.toList()) {
      if (key.startsWith(_keyPrefix)) await _oldStorage.delete(key: key);
    }
    return unit;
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
