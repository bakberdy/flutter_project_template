import 'dart:convert';

import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The last list on the device's [LocalStorage], one key per user id. An
/// unreadable value reads as no list; a storage error is a failure.
@Singleton(as: NotificationCache)
class LocalNotificationCache implements NotificationCache {
  LocalNotificationCache(this._storage);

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
          value: jsonEncode(items.map(_encode).toList()),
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
          if (entry is Map<String, Object?>) _decode(entry),
      ];
    } on Object {
      return null;
    }
  }

  Map<String, Object?> _encode(AppNotification n) => {
    'id': n.id,
    'type': n.type.name,
    'title': n.title,
    'message': n.message,
    'event_title': n.eventTitle,
    'created_at': n.createdAt.toIso8601String(),
    'is_read': n.isRead,
    'target_type': n.target.type.name,
    'event_id': n.target.eventId,
    'chat_id': n.target.chatId,
    'request_id': n.target.requestId,
    'decision_id': n.target.decisionId,
  };

  AppNotification _decode(Map<String, Object?> json) => AppNotification(
    id: json['id'] as String? ?? '',
    type:
        NotificationKind.values.asNameMap()[json['type']] ??
        NotificationKind.unknown,
    title: json['title'] as String? ?? '',
    message: json['message'] as String? ?? '',
    eventTitle: json['event_title'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String? ?? ''),
    isRead: json['is_read'] as bool? ?? false,
    target: NotificationTarget(
      type:
          NotificationTargetType.values.asNameMap()[json['target_type']] ??
          NotificationTargetType.none,
      eventId: json['event_id'] as String?,
      chatId: json['chat_id'] as String?,
      requestId: json['request_id'] as String?,
      decisionId: json['decision_id'] as String?,
    ),
  );
}
