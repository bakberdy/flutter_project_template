import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart';

/// Forgets the pending intent: on sign-out and when another account signs
/// in than the one whose session ended.
@lazySingleton
class ClearPendingIntentUseCase extends UseCase<Unit, NoParams> {
  ClearPendingIntentUseCase(this._repository);

  final PendingIntentRepository _repository;

  @override
  FutureEither<Unit> call(NoParams params) => _repository.clear();
}
