import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/data/models/pending_intent_model/pending_intent_model.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart';

/// Keeps the pending intent in the [LocalStorage] of the device as one JSON
/// value with its saving time.
///
/// An intent older than [lifetime] or unreadable is removed when read and
/// reads as empty.
///
/// A save that takes longer than [saveTimeout] fails like any other storage
/// failure, so the sign-in flow it precedes is never held back; the failure
/// goes to the log.
@Singleton(as: PendingIntentRepository)
class PendingIntentRepositoryImpl implements PendingIntentRepository {
  PendingIntentRepositoryImpl(this._storage, this._talker);

  static const key = 'pending_intent';

  /// How long an intent stays valid.
  static const lifetime = Duration(hours: 24);

  /// How long a save may take before it fails.
  static const saveTimeout = Duration(seconds: 2);

  final LocalStorage _storage;
  final Talker _talker;

  @override
  FutureEither<Unit> save(PendingIntent intent) => _guard('save', () async {
    await _storage
        .write(
          key: key,
          value: jsonEncode(
            PendingIntentModel.fromEntity(
              intent,
              savedAt: clock.now().toUtc(),
            ).toJson(),
          ),
        )
        .timeout(saveTimeout);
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
    } on Object catch (error, stackTrace) {
      _talker.error('Pending intent $operation failed', error, stackTrace);
      return Left(
        PendingIntentStorageFailure(source: '$runtimeType.$operation'),
      );
    }
  }

  PendingIntent? _decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final model = PendingIntentModel.fromJson(json);
      // A saving time in the future (the clock moved back) is invalid.
      final age = clock.now().difference(model.savedAt);
      if (age.isNegative || age > lifetime) return null;
      return model.toEntity();
    } on Object {
      return null;
    }
  }
}
