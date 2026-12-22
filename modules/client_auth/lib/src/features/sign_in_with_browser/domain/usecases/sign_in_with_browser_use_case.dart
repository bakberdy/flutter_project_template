import 'dart:async';

import 'package:client_auth/src/features/sign_in_with_browser/domain/analytics/browser_sign_in_events.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/repositories/browser_sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Sign in" or "Create account" on the provider's page in the browser.
@keycloakSignIn
@lazySingleton
class SignInWithBrowserUseCase extends UseCase<void, SignInMode> {
  SignInWithBrowserUseCase(this._repository, this._restrictions);

  final BrowserSignInRepository _repository;
  final AccountRestrictionRepository _restrictions;

  @override
  FutureEither<void> call(SignInMode params) async {
    final result = await _repository.signIn(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          failure is BrowserSignInCancelledFailure
              ? SignInWithBrowserUseCaseEvent.cancelled(params)
              : SignInWithBrowserUseCaseEvent.failure(params, failure),
        ),
      ),
      (_) {
        // A restriction held for an earlier account says nothing about this
        // one.
        _restrictions.clear();
        unawaited(
          Analytics.track(SignInWithBrowserUseCaseEvent.success(params)),
        );
      },
    );
    return result;
  }
}
