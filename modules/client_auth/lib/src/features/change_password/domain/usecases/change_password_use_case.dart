import 'dart:async';

import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_password/domain/analytics/change_password_events.dart';
import 'package:client_auth/src/features/change_password/domain/repositories/password_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Change password" on the provider's page in the browser. The input is the
/// ID of the account the app shows, null for a guest.
@lazySingleton
class ChangePasswordUseCase extends UseCase<void, String?> {
  ChangePasswordUseCase(this._repository);

  final PasswordRepository _repository;

  @override
  FutureEither<void> call(String? params) async {
    // Without the account there is nothing to compare the one of the browser
    // with, so the browser stays closed.
    final result = params == null
        ? Left<Failure, void>(UnauthorizedFailure(source: '$runtimeType'))
        : await _repository.change(userId: params);
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => failure is BrowserSignInCancelledFailure
              ? ChangePasswordUseCaseEvent.closed()
              : ChangePasswordUseCaseEvent.failure(failure),
          (_) => ChangePasswordUseCaseEvent.success(),
        ),
      ),
    );
    return result;
  }
}
