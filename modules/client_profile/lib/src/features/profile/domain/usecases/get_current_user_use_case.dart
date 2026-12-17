import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/profile/domain/usecases/user_profile_use_case_tracking.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

typedef GetCurrentUserParams = ({
  ApiCancelToken? cancelToken,
  Duration? timeout,
});

@lazySingleton
class GetCurrentUserUseCase extends UseCase<User?, GetCurrentUserParams> {
  GetCurrentUserUseCase(this._repository, this._restrictionHolder);
  final UserProfileRepository _repository;
  final AccountRestrictionHolder _restrictionHolder;

  @override
  FutureEither<User?> call(GetCurrentUserParams params) async {
    final session = await _repository.hasSession();
    final failure = session.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    if (!session.getOrElse(() => false)) return const Right(null);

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
  /// banned account gets the held reason, end date and appeal case (BRQ-01
  /// A19, D2), or just its status when none are known. The holder is not
  /// touched here: a late answer must not wipe fresh details. It is cleared
  /// on sign-out, sign-in, session end and a pending deletion.
  User _withRestriction(User user) {
    if (user.status != UserStatus.suspended &&
        user.status != UserStatus.banned) {
      return user;
    }
    final held = _restrictionHolder.current;
    return user.withRestriction(
      held != null && held.status == user.status
          ? held
          : AccountRestriction(status: user.status),
    );
  }
}
