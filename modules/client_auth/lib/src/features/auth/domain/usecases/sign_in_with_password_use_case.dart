import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/password_sign_in_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/domain/repositories/password_auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Signs in with a username and a password. A blank username or password
/// fails with [InvalidCredentialsFailure] and sends nothing; the username is
/// trimmed, the password is sent as typed.
@lazySingleton
class SignInWithPasswordUseCase
    extends UseCase<SignInOutcome, PasswordCredentials> {
  SignInWithPasswordUseCase(
    this._repository,
    this._registrationTokenHolder,
    this._restrictionHolder,
  );

  final PasswordAuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;
  final AccountRestrictionHolder _restrictionHolder;

  @override
  FutureEither<SignInOutcome> call(PasswordCredentials params) async {
    final username = params.username.trim();
    if (username.isEmpty || params.password.isEmpty) {
      return Left(InvalidCredentialsFailure(source: '$runtimeType'));
    }
    final result = await _repository.signIn(
      PasswordCredentials(username: username, password: params.password),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(SignInWithPasswordUseCaseEvent.failure(failure)),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokenHolder, _restrictionHolder);
        unawaited(
          Analytics.track(
            SignInWithPasswordUseCaseEvent.success(
              outcome: outcome.analyticsName,
            ),
          ),
        );
      },
    );
    return result;
  }
}
