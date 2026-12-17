import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/provider_sign_in_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Continue with Google" (BRQ-01 S4, iOS and Android): Google's picker,
/// then the token exchange. A linked identity signs in; a new one keeps
/// its registration token for the registration (S4.2 → S5).
@lazySingleton
class SignInWithGoogleUseCase extends UseCase<SignInOutcome, NoParams> {
  SignInWithGoogleUseCase(
    this._provider,
    this._repository,
    this._registrationTokenHolder,
    this._restrictionHolder,
  );

  final GoogleIdentityProvider _provider;
  final AuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;
  final AccountRestrictionHolder _restrictionHolder;

  /// Whether the button is offered on this platform.
  bool get isAvailable => _provider.isAvailable.getOrElse(() => false);

  @override
  FutureEither<SignInOutcome> call(NoParams params) async {
    final idToken = await _provider.requestIdToken();
    final result = await idToken.fold(
      (failure) => Future.value(Left<Failure, SignInOutcome>(failure)),
      _repository.signInWithGoogle,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          failure is ProviderSignInCancelledFailure
              ? ProviderSignInUseCaseEvent.cancelled(IdentityProvider.google)
              : ProviderSignInUseCaseEvent.failure(
                  IdentityProvider.google,
                  failure,
                ),
        ),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokenHolder, _restrictionHolder);
        unawaited(
          Analytics.track(
            ProviderSignInUseCaseEvent.success(
              IdentityProvider.google,
              outcome: outcome.analyticsName,
            ),
          ),
        );
      },
    );
    return result;
  }
}
