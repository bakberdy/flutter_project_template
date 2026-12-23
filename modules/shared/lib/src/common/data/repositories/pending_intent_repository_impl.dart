import 'dart:async';

import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/data/datasources/pending_intent_local_data_source.dart';
import 'package:shared/src/common/data/models/pending_intent_model/pending_intent_model.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart';

/// Keeps the pending intent on the device with its saving time.
///
/// An intent older than [lifetime] or unreadable is removed when read and
/// reads as empty.
///
/// A save that takes longer than [saveTimeout] fails like any other storage
/// failure, so the sign-in flow it precedes is never held back; the failure
/// goes to the log.
@Singleton(as: PendingIntentRepository)
class PendingIntentRepositoryImpl implements PendingIntentRepository {
  PendingIntentRepositoryImpl(this._local, this._talker);

  /// How long an intent stays valid.
  static const lifetime = Duration(hours: 24);

  /// How long a save may take before it fails.
  static const saveTimeout = Duration(seconds: 2);

  final PendingIntentLocalDataSource _local;
  final Talker _talker;

  @override
  FutureEither<Unit> save(PendingIntent intent) => _guard('save', () async {
    await _local
        .write(
          PendingIntentModel.fromEntity(intent, savedAt: clock.now().toUtc()),
        )
        .timeout(saveTimeout);
    return unit;
  });

  @override
  FutureEither<PendingIntent?> take() => _guard('take', () async {
    final intent = await _read();
    await _local.delete();
    return intent;
  });

  @override
  FutureEither<PendingIntent?> peek() => _guard('peek', _read);

  @override
  FutureEither<Unit> clear() => _guard('clear', () async {
    await _local.delete();
    return unit;
  });

  Future<PendingIntent?> _read() async {
    final saved = await _local.read();
    if (saved == null) return null;
    final intent = _isValid(saved) ? saved.toEntity() : null;
    if (intent == null) await _local.delete();
    return intent;
  }

  /// A saving time in the future (the clock moved back) is invalid too.
  bool _isValid(PendingIntentModel saved) {
    final age = clock.now().difference(saved.savedAt);
    return !age.isNegative && age <= lifetime;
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
}
