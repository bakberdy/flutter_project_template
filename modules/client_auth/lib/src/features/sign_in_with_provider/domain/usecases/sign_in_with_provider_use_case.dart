import 'dart:async';

import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/common/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/common/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/analytics/provider_sign_in_events.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Continue with Apple" or "Continue with Google": the provider's sheet,
/// then the token exchange. A linked identity signs in; a new one keeps its
/// registration token for the registration.
@lazySingleton
class SignInWithProviderUseCase
    extends UseCase<SignInOutcome, IdentityProvider> {
  SignInWithProviderUseCase(
    this._apple,
    this._google,
    this._repository,
    this._registrationTokenHolder,
    this._restrictionHolder,
  );

  final AppleIdentityProvider _apple;
  final GoogleIdentityProvider _google;
  final AuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;
  final AccountRestrictionHolder _restrictionHolder;

  /// Whether [provider]'s button is offered on this platform.
  bool isAvailable(IdentityProvider provider) => switch (provider) {
    IdentityProvider.apple => _apple.isAvailable,
    IdentityProvider.google => _google.isAvailable,
  }.getOrElse(() => false);

  @override
  FutureEither<SignInOutcome> call(IdentityProvider params) async {
    final result = await _exchange(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          failure is ProviderSignInCancelledFailure
              ? ProviderSignInUseCaseEvent.cancelled(params)
              : ProviderSignInUseCaseEvent.failure(params, failure),
        ),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokenHolder, _restrictionHolder);
        unawaited(
          Analytics.track(
            ProviderSignInUseCaseEvent.success(
              params,
              outcome: outcome.analyticsName,
            ),
          ),
        );
      },
    );
    return result;
  }

  /// The provider's sheet, then the exchange of what it returned.
  FutureEither<SignInOutcome> _exchange(IdentityProvider provider) async {
    switch (provider) {
      case IdentityProvider.apple:
        final credential = await _apple.requestCredential();
        return credential.fold(
          (failure) => Future.value(Left<Failure, SignInOutcome>(failure)),
          _repository.signInWithApple,
        );
      case IdentityProvider.google:
        final idToken = await _google.requestIdToken();
        return idToken.fold(
          (failure) => Future.value(Left<Failure, SignInOutcome>(failure)),
          _repository.signInWithGoogle,
        );
    }
  }
}
