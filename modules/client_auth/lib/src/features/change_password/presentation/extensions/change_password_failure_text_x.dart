import 'package:client_auth/src/common/presentation/extensions/browser_sign_in_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_password/domain/failures/change_password_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The localized text of a password change that failed.
extension ChangePasswordFailureTextX on Failure {
  String changePasswordMessage(BuildContext context) => switch (this) {
    AnotherAccountChangedFailure() => context.l10n.authChangeAnotherAccount,
    PasswordNotChangedFailure() => context.l10n.authChangeUnavailable,
    _ => browserSignInMessage(context),
  };
}
