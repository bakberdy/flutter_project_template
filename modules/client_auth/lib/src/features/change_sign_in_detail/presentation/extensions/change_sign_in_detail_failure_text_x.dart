import 'package:client_auth/src/common/presentation/extensions/browser_sign_in_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/failures/change_sign_in_detail_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The localized text of a failure of a change in the browser.
extension ChangeSignInDetailFailureTextX on Failure {
  String changeSignInDetailMessage(BuildContext context) => switch (this) {
    AnotherAccountChangedFailure() => context.l10n.authChangeAnotherAccount,
    SignInDetailNotChangedFailure() => context.l10n.authChangeUnavailable,
    _ => browserSignInMessage(context),
  };
}
