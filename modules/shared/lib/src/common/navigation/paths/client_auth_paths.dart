import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the auth flows that other modules and the app open.
abstract final class ClientAuthPaths {
  /// A root path: the risk acknowledgment. It pops with `true`
  /// once accepted.
  static const String riskAcknowledgment = '/risk-acknowledgment/:kind';

  /// A root path: the sign-in flow, a real route above whatever the person
  /// sees. Only a guest, or a person whose session ended and who signs in
  /// again, can open it.
  static const String signIn = '/sign-in';

  /// Root paths, for a signed-in person only: the pages that open the browser
  /// to change the password or the e-mail address.
  static const String changePassword = '/change-password';
  static const String changeEmail = '/change-email';

  /// [mode] is the `name` of `SignInMode`.
  static String signInWith({String? mode}) =>
      buildClientPath(signIn, query: {'mode': mode});

  static String riskAcknowledgmentFor(String kind) =>
      buildClientPath(riskAcknowledgment, params: {'kind': kind});
}
