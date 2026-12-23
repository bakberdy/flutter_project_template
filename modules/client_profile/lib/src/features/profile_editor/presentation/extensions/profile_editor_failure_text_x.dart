import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/rules/display_name_rule.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The localized text of a failure of the profile editor.
extension ProfileEditorFailureTextX on Failure {
  /// The inline error under the name field, or null when the failure is
  /// shown elsewhere.
  String? displayNameMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      DisplayNameTooShortFailure(:final minLength) =>
        l10n.profileEditorNameTooShort(minLength),
      DisplayNameTooLongFailure(:final maxLength) =>
        l10n.profileEditorNameTooLong(maxLength),
      DisplayNameInvalidFailure() => l10n.profileEditorNameInvalid(
        DisplayNameRule.minLength,
        DisplayNameRule.maxLength,
      ),
      DisplayNameNotAllowedFailure() => l10n.profileEditorNameNotAllowed,
      DisplayNameRejectedFailure(:final details) =>
        details?.fieldErrors?.backendMessageForAnyField(
          DisplayNameRejectedFailure.fieldNames,
        ),
      _ => null,
    };
  }
}
