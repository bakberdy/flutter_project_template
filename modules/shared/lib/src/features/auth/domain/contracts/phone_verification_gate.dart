/// The phone requirement before an action that needs one: accounts that
/// signed in with Apple or Google verify a phone first.
///
/// A flow with such an action calls [ensureVerified] and continue only when it completes with true. The
/// sign-in module implements it; the client app provides it.
abstract interface class PhoneVerificationGate {
  /// True at once when the current account has a verified phone;
  /// otherwise opens the phone verification and completes with true only
  /// after the phone is verified or the account link is confirmed, and
  /// with false when the person backs out or the link is refused.
  Future<bool> ensureVerified();
}
