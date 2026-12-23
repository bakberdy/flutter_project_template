import 'dart:convert';

import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The first page of each user in the [SecureStorage], one key per user id:
/// the titles and messages are personal data. A storage error is thrown, and
/// the repository maps it.
abstract interface class NotificationCacheLocalDataSource {
  /// The list of [userId]; null when none is kept or it is unreadable.
  Future<List<NotificationModel>?> read(String userId);

  Future<void> write(String userId, List<NotificationModel> items);

  /// Deletes the lists of every user.
  Future<void> clear();

  /// Deletes the lists that older versions kept in the [LocalStorage]. They
  /// are never read.
  Future<void> clearOldCopies();
}

@LazySingleton(as: NotificationCacheLocalDataSource)
class NotificationCacheLocalDataSourceImpl
    implements NotificationCacheLocalDataSource {
  const NotificationCacheLocalDataSourceImpl(this._storage, this._oldStorage);

  static const _keyPrefix = 'notification_center_';

  final SecureStorage _storage;
  final LocalStorage _oldStorage;

  @override
  Future<List<NotificationModel>?> read(String userId) async {
    final raw = await _storage.read(key: '$_keyPrefix$userId');
    return raw == null ? null : _parse(raw);
  }

  @override
  Future<void> write(String userId, List<NotificationModel> items) =>
      _storage.write(
        key: '$_keyPrefix$userId',
        value: jsonEncode([for (final item in items) item.toJson()]),
      );

  @override
  Future<void> clear() async {
    for (final key in (await _storage.readAll()).keys.toList()) {
      if (key.startsWith(_keyPrefix)) await _storage.delete(key: key);
    }
  }

  @override
  Future<void> clearOldCopies() async {
    for (final key in (await _oldStorage.readAll()).keys.toList()) {
      if (key.startsWith(_keyPrefix)) await _oldStorage.delete(key: key);
    }
  }

  static List<NotificationModel>? _parse(String raw) {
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
