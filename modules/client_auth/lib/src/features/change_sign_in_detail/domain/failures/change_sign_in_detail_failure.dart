import 'package:core/core.dart';

/// The page that changes a sign-in detail ended in a way the person has to
/// know about. Closing it or pressing Cancel is a
/// `BrowserSignInCancelledFailure`, as at the sign-in.
sealed class ChangeSignInDetailFailure extends Failure {
  const ChangeSignInDetailFailure({required super.source});
}

/// The person signed in to another account on the page, and changed that one.
/// The session of the app stays as it was.
final class AnotherAccountChangedFailure extends ChangeSignInDetailFailure {
  const AnotherAccountChangedFailure({required super.source});
}

/// The provider did not make the change: the realm does not offer it, or it
/// did not say how the page ended.
final class SignInDetailNotChangedFailure extends ChangeSignInDetailFailure {
  const SignInDetailNotChangedFailure({required super.source});
}
