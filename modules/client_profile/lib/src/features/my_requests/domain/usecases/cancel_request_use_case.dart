import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Cancels the pending join request of an event from its request (BRQ-02 S8
/// step 4, BRQ-05 S2 step 3, AC15). Returns true when the request changed, so
/// it is read again: a cancelled request, and one that is no longer pending
/// (decided, expired or cancelled meanwhile, as the server's code). Any other
/// failure stays a failure.
@lazySingleton
class CancelRequestUseCase extends UseCase<bool, String> {
  CancelRequestUseCase(this._canceller);

  final JoinRequestCanceller _canceller;

  static const _changedCodes = {
    'JOIN_REQUEST_NOT_PENDING',
    'JOIN_REQUEST_NOT_FOUND',
  };

  @override
  FutureEither<bool> call(String params) async =>
      (await _canceller.cancel(params)).fold(
        (failure) => _changedCodes.contains(failure.details?.errorCode)
            ? const Right(true)
            : Left(failure),
        (_) => const Right(true),
      );
}
