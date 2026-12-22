import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The localized text of a failure of the sign-in in the browser.
extension BrowserSignInFailureTextX on Failure {
  String browserSignInMessage(BuildContext context) => switch (this) {
    NoBrowserFailure() => context.l10n.authBrowserNoBrowser,
    BrowserSignInRefusedFailure() => context.l10n.authBrowserRefused,
    _ => messageTextOrDefault(context),
  };
}
