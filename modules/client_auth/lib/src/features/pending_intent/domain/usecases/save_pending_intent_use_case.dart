import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Stores what a guest was about to do, replacing any earlier intent (BRQ-01
/// R4, S2; Story 101.7, D3).
@lazySingleton
class SavePendingIntentUseCase extends UseCase<Unit, PendingIntent> {
  SavePendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<Unit> call(PendingIntent params) => _store.save(params);
}
