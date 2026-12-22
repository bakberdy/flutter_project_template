import 'package:core/core.dart';

/// Signing in on the provider's page in the browser did not complete. No
/// connection and an unavailable server are the failures of `core`.
sealed class BrowserSignInFailure extends Failure {
  const BrowserSignInFailure({required super.source, super.details});
}

/// The person closed the browser: they changed their mind, nothing is wrong.
final class BrowserSignInCancelledFailure extends BrowserSignInFailure {
  const BrowserSignInCancelledFailure({required super.source});
}

/// The device has no browser that can show the page (Android).
final class NoBrowserFailure extends BrowserSignInFailure {
  const NoBrowserFailure({required super.source});
}

/// The provider refused the sign-in (an OAuth error answer).
final class BrowserSignInRefusedFailure extends BrowserSignInFailure {
  const BrowserSignInRefusedFailure({required super.source});
}
