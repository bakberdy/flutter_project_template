import 'dart:async';

import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:client_auth/src/features/registration/domain/rules/display_name_rule.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_documents.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Creates the account and signs in (BRQ-01 S5.2–S5.5, R9–R11, A13, A14,
/// A16). Nothing is sent without C1 ([ConsentRequiredFailure]), with a
/// name outside 2–40 characters after trimming ([DisplayNameFailure]) or
/// without a held registration token ([RegistrationTokenInvalidFailure]).
/// The date of birth is sent as entered, also under 18: the backend
/// refuses it and flags the identity (A14, AC10, D5). The consents carry
/// the C1 documents and, with C5, the marketing consent (D4). The token is
/// cleared once redeemed or when the attempt ends ([endsRegistration],
/// D6); the session tokens are stored by the repository.
@lazySingleton
class RegisterUserUseCase extends UseCase<String, RegisterUserParams> {
  RegisterUserUseCase(this._repository, this._registrationTokenHolder);

  final RegistrationRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;

  @override
  FutureEither<String> call(RegisterUserParams params) async {
    final source = '$runtimeType';
    if (!params.c1Granted) return Left(ConsentRequiredFailure(source: source));
    final displayName = params.displayName.trim();
    final nameFailure = validateDisplayName(displayName, source: source);
    if (nameFailure != null) return Left(nameFailure);
    final token = _registrationTokenHolder.current;
    if (token == null) {
      return Left(RegistrationTokenInvalidFailure(source: source));
    }

    final types = RegistrationDocuments.requiredTypes(
      c5Granted: params.c5Granted,
    );
    final result = await _repository.register(
      RegistrationSubmission(
        registrationToken: token.value,
        c5Granted: params.c5Granted,
        documents: [
          for (final type in types)
            ...params.documents.where((document) => document.type == type),
        ],
        dateOfBirth: params.dateOfBirth,
        displayName: displayName,
        interestIds: params.interestIds.toSet().toList(),
        cityId: params.cityId,
      ),
    );
    result.fold(
      (failure) {
        if (endsRegistration(failure)) _registrationTokenHolder.clear();
        unawaited(Analytics.track(RegisterUserUseCaseEvent.failure(failure)));
      },
      (_) {
        _registrationTokenHolder.clear();
        unawaited(
          Analytics.track(
            RegisterUserUseCaseEvent.success(c5Granted: params.c5Granted),
          ),
        );
      },
    );
    return result;
  }

  /// Whether [failure] ends this registration attempt, so the held token
  /// can no longer be redeemed: the token is refused or used, the identity
  /// has an account, or the backend refused the age (A14, AC10: it flags
  /// the identity; a later attempt starts with a new sign-in).
  static bool endsRegistration(Failure failure) => switch (failure) {
    RegistrationTokenInvalidFailure() ||
    IdentityAlreadyRegisteredFailure() ||
    RegistrationSessionNotSavedFailure() ||
    RegistrationAgeFailure() => true,
    _ => false,
  };

  /// The failure of a [trimmed] name outside 2–40 characters, or null.
  static DisplayNameFailure? validateDisplayName(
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
