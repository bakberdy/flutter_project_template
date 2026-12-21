import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';
import 'package:shared/src/common/domain/repositories/account_restriction_repository.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';
import 'package:shared/src/features/current_user/domain/usecases/user_profile_use_case_tracking.dart';

typedef GetCurrentUserParams = ({
  ApiCancelToken? cancelToken,
  Duration? timeout,
});

@lazySingleton
class GetCurrentUserUseCase extends UseCase<User?, GetCurrentUserParams> {
  GetCurrentUserUseCase(this._repository, this._restrictions);
  final UserRepository _repository;
  final AccountRestrictionRepository _restrictions;

  @override
  FutureEither<User?> call(GetCurrentUserParams params) async {
    final session = await _repository.hasSession();
    final failure = session.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    if (!session.getOrElse(() => false)) {
      // Nobody is signed in: the user saved on the device is stale.
      await _repository.forgetSavedUser();
      return const Right(null);
    }

    final result = trackUserProfileUseCase(
      _repository
          .getCurrentUser(cancelToken: params.cancelToken)
          .then(
            (result) => result.map(_withRestriction),
          ),
      'get_current_user',
    );
    final timeout = params.timeout;
    return timeout == null
        ? result
        : result.timeout(
            timeout,
            onTimeout: () => const Left(
              TimeoutFailure(
                source: 'GetCurrentUserUseCase.timeout',
                details: FailureDetails(statusCode: 0),
              ),
            ),
          );
  }

  /// The current-account response carries the status only: a suspended or
  /// banned account gets the held reason and end date, or just its status
  /// when none are known. The restriction repository is not touched here: a
  /// late answer must not wipe fresh details. It is cleared on sign-out,
  /// sign-in, session end and a pending deletion.
  User _withRestriction(User user) {
    if (user.status != UserStatus.suspended &&
        user.status != UserStatus.banned) {
      return user;
    }
    final held = _restrictions.current;
    return user.withRestriction(
      held != null && held.status == user.status
          ? held
          : AccountRestriction(status: user.status),
    );
  }
}
