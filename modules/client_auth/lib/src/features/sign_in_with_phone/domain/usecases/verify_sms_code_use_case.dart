import 'dart:async';

import 'package:client_auth/src/common/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_auth/src/common/domain/usecases/sign_in_outcome_tracking.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Verifies the SMS code. An existing account is signed
/// in (its tokens stored); a new number keeps its registration token in
/// the [RegistrationTokenRepository] for the registration.
@lazySingleton
class VerifySmsCodeUseCase extends UseCase<SignInOutcome, VerifySmsCodeParams> {
  VerifySmsCodeUseCase(
    this._repository,
    this._registrationTokens,
    this._restrictions,
  );

  final AuthRepository _repository;
  final RegistrationTokenRepository _registrationTokens;
  final AccountRestrictionRepository _restrictions;

  @override
  FutureEither<SignInOutcome> call(VerifySmsCodeParams params) async {
    final result = await _repository.verifySmsCode(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(VerifySmsCodeUseCaseEvent.failure(failure)),
      ),
      (outcome) {
        outcome.applyTo(_registrationTokens, _restrictions);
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
