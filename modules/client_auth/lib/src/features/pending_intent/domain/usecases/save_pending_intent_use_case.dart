import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Stores what a signed-out person was about to do, replacing any earlier
/// intent.
@lazySingleton
class SavePendingIntentUseCase extends UseCase<Unit, PendingIntent> {
  SavePendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<Unit> call(PendingIntent params) => _store.save(params);
}
