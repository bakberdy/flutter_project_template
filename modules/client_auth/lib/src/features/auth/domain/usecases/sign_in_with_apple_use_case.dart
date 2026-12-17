import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/provider_sign_in_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Continue with Apple" (BRQ-01 S4, iOS only): Apple's sheet, then the
/// token exchange. A linked identity signs in; a new one keeps its
/// registration token for the registration (S4.2 → S5).
@lazySingleton
class SignInWithAppleUseCase extends UseCase<SignInOutcome, NoParams> {
  SignInWithAppleUseCase(
    this._provider,
    this._repository,
    this._registrationTokenHolder,
    this._restrictionHolder,
  );

  final AppleIdentityProvider _provider;
  final AuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;
  final AccountRestrictionHolder _restrictionHolder;

  /// Whether the button is offered on this platform.
  bool get isAvailable => _provider.isAvailable.getOrElse(() => false);

  @override
  FutureEither<SignInOutcome> call(NoParams params) async {
    final credential = await _provider.requestCredential();
    final result = await credential.fold(
      (failure) => Future.value(Left<Failure, SignInOutcome>(failure)),
      _repository.signInWithApple,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          failure is ProviderSignInCancelledFailure
              ? ProviderSignInUseCaseEvent.cancelled(IdentityProvider.apple)
              : ProviderSignInUseCaseEvent.failure(
                  IdentityProvider.apple,
                  failure,
                ),
        ),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokenHolder, _restrictionHolder);
        unawaited(
          Analytics.track(
            ProviderSignInUseCaseEvent.success(
              IdentityProvider.apple,
              outcome: outcome.analyticsName,
            ),
          ),
        );
      },
    );
    return result;
  }
}
