import 'dart:async';

import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:client_auth/src/features/registration/domain/rules/display_name_rule.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Creates the account and signs in. Nothing is sent without every required
/// consent ([ConsentRequiredFailure]), with a name outside 2–40 characters
/// after trimming ([DisplayNameFailure]) or without a held registration
/// token ([RegistrationTokenInvalidFailure]). The consents sent are the
/// granted ones, with the versions shown. The token is cleared once
/// redeemed or when the attempt ends ([_endsRegistration]); the session
/// tokens are stored by the repository.
@lazySingleton
class RegisterUserUseCase extends UseCase<String, RegisterUserParams> {
  RegisterUserUseCase(this._repository, this._registrationTokens);

  final RegistrationRepository _repository;
  final RegistrationTokenRepository _registrationTokens;

  @override
  FutureEither<String> call(RegisterUserParams params) async {
    final source = '$runtimeType';
    final granted = [
      for (final consent in params.consents)
        if (params.grantedIds.contains(consent.id)) consent,
    ];
    final requiredMissing = params.consents.any(
      (consent) => consent.isRequired && !granted.contains(consent),
    );
    if (requiredMissing) {
      return Left(ConsentRequiredFailure(source: source));
    }
    final displayName = params.displayName.trim();
    final nameFailure = _validateDisplayName(displayName, source: source);
    if (nameFailure != null) return Left(nameFailure);
    final token = _registrationTokens.current;
    if (token == null) {
      return Left(RegistrationTokenInvalidFailure(source: source));
    }

    final result = await _repository.register(
      RegistrationSubmission(
        registrationToken: token.value,
        consents: granted,
        displayName: displayName,
      ),
    );
    result.fold(
      (failure) {
        if (_endsRegistration(failure)) _registrationTokens.clear();
        unawaited(Analytics.track(RegisterUserUseCaseEvent.failure(failure)));
      },
      (_) {
        _registrationTokens.clear();
        unawaited(
          Analytics.track(
            RegisterUserUseCaseEvent.success(grantedCount: granted.length),
          ),
        );
      },
    );
    return result;
  }

  /// Whether [failure] ends this registration attempt, so the held token
  /// can no longer be redeemed: the token is refused or used, the identity
  /// has an account, or the session could not be saved.
  static bool _endsRegistration(Failure failure) => switch (failure) {
    RegistrationTokenInvalidFailure() ||
    IdentityAlreadyRegisteredFailure() ||
    RegistrationSessionNotSavedFailure() => true,
    _ => false,
  };

  /// The failure of a [trimmed] name outside 2–40 characters, or null.
  static DisplayNameFailure? _validateDisplayName(
    String trimmed, {
    required String source,
  }) {
    final length = DisplayNameRule.lengthOf(trimmed);
    if (length < DisplayNameRule.minLength) {
      return DisplayNameTooShortFailure(
        minLength: DisplayNameRule.minLength,
        source: source,
      );
    }
    if (length > DisplayNameRule.maxLength) {
      return DisplayNameTooLongFailure(
        maxLength: DisplayNameRule.maxLength,
        source: source,
      );
    }
    return null;
  }
}
