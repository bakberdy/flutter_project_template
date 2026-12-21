import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart';

/// Stores what a signed-out person was about to do, replacing any earlier
/// intent.
@lazySingleton
class SavePendingIntentUseCase extends UseCase<Unit, PendingIntent> {
  SavePendingIntentUseCase(this._repository);

  final PendingIntentRepository _repository;

  @override
  FutureEither<Unit> call(PendingIntent params) => _repository.save(params);
}
