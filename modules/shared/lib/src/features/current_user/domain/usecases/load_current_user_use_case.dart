import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';
import 'package:shared/src/features/current_user/domain/usecases/user_profile_use_case_tracking.dart';

/// How long one load of the current user may take.
const currentUserRequestTimeout = Duration(seconds: 10);

/// How long a caller waits for a running load to end.
const settledUserTimeout = Duration(seconds: 5);

/// Loads the user of the stored session: one answer, null when nobody is
/// signed in. Cancelling the stream cancels the request, and its answer is
/// dropped.
@lazySingleton
class LoadCurrentUserUseCase implements ObservableUseCase<User?, NoParams> {
  LoadCurrentUserUseCase(this._users);

  final UserRepository _users;

  @override
  StreamEither<User?> connect(NoParams params) => Stream.multi((controller) {
    final cancelToken = ApiCancelToken();
    controller.onCancel = cancelToken.cancel;
    unawaited(
      _load(cancelToken)
          .then(controller.add, onError: controller.addError)
          .whenComplete(controller.close),
    );
  });

  @override
  Future<void> disconnect() async {}

  /// A request that takes longer than [currentUserRequestTimeout] fails.
  FutureEither<User?> _load(ApiCancelToken cancelToken) async {
    final session = await _users.hasSession();
    final failure = session.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    if (!session.getOrElse(() => false)) {
      // Nobody is signed in: the user saved on the device is stale.
      await _users.forgetSavedUser();
      return const Right(null);
    }
    return trackUserProfileUseCase<User?>(
      _users
          .getCurrentUser(cancelToken: cancelToken)
          .timeout(
            currentUserRequestTimeout,
            onTimeout: () => const Left(
              TimeoutFailure(
                source: 'LoadCurrentUserUseCase.timeout',
                details: FailureDetails(statusCode: 0),
              ),
            ),
          ),
      'get_current_user',
    );
  }
}
