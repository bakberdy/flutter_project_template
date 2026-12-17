import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Forgets the pending intent: on sign-out and when another account signs
/// in than the one whose session ended (Story 101.7, D6).
@lazySingleton
class ClearPendingIntentUseCase extends UseCase<Unit, NoParams> {
  ClearPendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<Unit> call(NoParams params) => _store.clear();
}
