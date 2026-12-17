import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Verifies the SMS code (BRQ-01 S3.3–S3.4). An existing account is signed
/// in (its tokens stored); a new number keeps its registration token in
/// the [RegistrationTokenHolder] for the registration (S5, D5).
@lazySingleton
class VerifySmsCodeUseCase extends UseCase<SignInOutcome, VerifySmsCodeParams> {
  VerifySmsCodeUseCase(
    this._repository,
    this._registrationTokenHolder,
    this._restrictionHolder,
  );

  final AuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;
  final AccountRestrictionHolder _restrictionHolder;

  @override
  FutureEither<SignInOutcome> call(VerifySmsCodeParams params) async {
    final result = await _repository.verifySmsCode(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(VerifySmsCodeUseCaseEvent.failure(failure)),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokenHolder, _restrictionHolder);
        unawaited(
          Analytics.track(
            VerifySmsCodeUseCaseEvent.success(
              outcome: switch (outcome) {
                SignedIn() => 'signed_in',
                RegistrationRequired() => 'registration_required',
              },
            ),
          ),
        );
      },
    );
    return result;
  }
}
