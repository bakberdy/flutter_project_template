import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the auth flows that other modules and the app open (BRQ-01).
abstract final class ClientAuthPaths {
  /// A root path: the phone verification, pushed over the whole app (Story
  /// 101.4). It pops with `true` once the phone is verified.
  static const String phoneVerification = '/verify-phone';

  /// A root path: the risk acknowledgment (Story 104.1). It pops with `true`
  /// once accepted.
  static const String riskAcknowledgment = '/risk-acknowledgment/:kind';

  /// A root path: the sign-in flow, a real route above whatever the person
  /// sees. Only a guest, or a person whose session ended and who signs in
  /// again, can open it; the steps below it (`/sign-in/code`) are never opened
  /// by path.
  static const String signIn = '/sign-in';

  /// A root path: the registration, a real route above whatever the person
  /// sees. It opens under the same conditions as [signIn] and replaces it.
  static const String signUp = '/sign-up';

  /// [mode] is the `name` of `SignInMode`.
  static String signInWith({String? mode}) =>
      buildClientPath(signIn, query: {'mode': mode});

  static String riskAcknowledgmentFor(String kind) =>
      buildClientPath(riskAcknowledgment, params: {'kind': kind});
}
