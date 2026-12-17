import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_rate_limited_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/display_name_rule.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The localized text of a failure of the registration.
extension RegistrationFailureTextX on Failure {
  /// The message of this failure; a backend error code the registration
  /// does not know shows the generic error, transport failures their
  /// shared message.
  String registrationMessage(BuildContext context) {
    final l10n = context.l10n;
    final nameMessage = displayNameMessage(context);
    if (nameMessage != null) return nameMessage;
    return switch (this) {
      ConsentRequiredFailure() => l10n.registrationErrorConsentRequired,
      UnderMinimumAgeFailure(:final minimumAge) =>
        l10n.registrationErrorUnderAge(minimumAge),
      RegistrationBlockedFailure(:final retryAt) =>
        retryAt == null
            ? l10n.registrationErrorBlockedNoDate
            : l10n.registrationErrorBlocked(
                MaterialLocalizations.of(context)
                    .formatFullDate(retryAt.toLocal()),
              ),
      RegistrationTokenInvalidFailure() => l10n.registrationErrorTokenInvalid,
      DocumentVersionNotCurrentFailure() =>
        l10n.registrationErrorDocumentsChanged,
      CatalogItemInvalidFailure() => l10n.registrationErrorCatalogInvalid,
      IdentityAlreadyRegisteredFailure() =>
        l10n.registrationErrorAlreadyRegistered,
      RegistrationRateLimitedFailure(:final retryAt) => switch (retryAt) {
        null => l10n.registrationErrorRateLimitedNoTime,
        final retryAt => _rateLimitedMessage(context, retryAt.toLocal()),
      },
      RegistrationSessionNotSavedFailure() =>
        l10n.registrationErrorSessionNotSaved,
      BackendFailure() => SharedLocalizations.of(context).errorUnknown,
      _ => messageTextOrDefault(context),
    };
  }

  /// The inline error under the name field, or null when the failure is
  /// shown elsewhere (BRQ-01 A16).
  String? displayNameMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      DisplayNameTooShortFailure(:final minLength) =>
        l10n.registrationNameTooShort(minLength),
      DisplayNameTooLongFailure(:final maxLength) =>
        l10n.registrationNameTooLong(maxLength),
      DisplayNameInvalidFailure() => l10n.registrationNameInvalid(
        DisplayNameRule.minLength,
        DisplayNameRule.maxLength,
      ),
      DisplayNameNotAllowedFailure() => l10n.registrationNameNotAllowed,
      _ => null,
    };
  }
}

/// The retry time of a rate limit; with the date when it is not today.
String _rateLimitedMessage(BuildContext context, DateTime retryAt) {
  final l10n = context.l10n;
  final material = MaterialLocalizations.of(context);
  final time = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(retryAt),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  final today = DateUtils.dateOnly(clock.now().toLocal());
  return DateUtils.isSameDay(retryAt, today)
      ? l10n.registrationErrorRateLimited(time)
      : l10n.registrationErrorRateLimitedOn(
          material.formatMediumDate(retryAt),
          time,
        );
}
