import 'dart:convert';

import 'package:client_auth/src/features/pending_intent/domain/failures/pending_intent_storage_failure.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Keeps the pending intent in the [LocalStorage] of the device as one JSON
/// value with its saving time (BRQ-01 R4, A5; Story 101.7, D1, D2).
///
/// An intent older than [lifetime] or unreadable is removed when read and
/// reads as empty.
@Singleton(as: PendingIntentStore)
class LocalPendingIntentStore implements PendingIntentStore {
  LocalPendingIntentStore(this._storage);

  static const key = 'pending_intent';

  /// How long an intent stays valid (A5).
  static const lifetime = Duration(hours: 24);

  final LocalStorage _storage;

  @override
  FutureEither<Unit> save(PendingIntent intent) => _guard('save', () async {
    await _storage.write(
      key: key,
      value: jsonEncode({
        ..._encode(intent),
        'saved_at': clock.now().toUtc().toIso8601String(),
      }),
    );
    return unit;
  });

  @override
  FutureEither<PendingIntent?> take() => _guard('take', () async {
    final intent = await _read();
    await _storage.delete(key: key);
    return intent;
  });

  @override
  FutureEither<PendingIntent?> peek() => _guard('peek', _read);

  @override
  FutureEither<Unit> clear() => _guard('clear', () async {
    await _storage.delete(key: key);
    return unit;
  });

  Future<PendingIntent?> _read() async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;
    final intent = _decode(raw);
    if (intent == null) await _storage.delete(key: key);
    return intent;
  }

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(
        PendingIntentStorageFailure(source: '$runtimeType.$operation'),
      );
    }
  }

  static Map<String, Object?> _encode(PendingIntent intent) => switch (intent) {
    PendingTabDestination(:final tab) => {'kind': 'tab', 'tab': tab.name},
    PendingProfileDestination(:final userId) => {
      'kind': 'profile',
      'user_id': userId,
    },
    PendingRequestDestination(:final requestId) => {
      'kind': 'request',
      'request_id': requestId,
    },
    PendingAction(:final type, :final eventId, :final token) => {
      'kind': 'action',
      'type': type,
      'event_id': eventId,
      'token': token,
    },
  };

  PendingIntent? _decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final savedAt = DateTime.parse(json['saved_at'] as String);
      // A saving time in the future (the clock moved back) is invalid.
      final age = clock.now().difference(savedAt);
      if (age.isNegative || age > lifetime) return null;
      return switch (json['kind']) {
        'tab' => PendingDestination.tab(
          ClientMainTab.values.byName(json['tab'] as String),
        ),
        'profile' => PendingDestination.profile(json['user_id'] as String),
        'request' => PendingDestination.request(json['request_id'] as String),
        'action' => PendingAction(
          type: json['type'] as String,
          eventId: json['event_id'] as String?,
          token: json['token'] as String?,
        ),
        _ => null,
      };
    } on Object {
      return null;
    }
  }
}
