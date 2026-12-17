/// The phone requirement before the first join or publication (BRQ-01
/// R6, FR-002): Apple / Google accounts verify a phone first.
///
/// The join (Epic 104) and publish (Epic 105) flows call
/// [ensureVerified] and continue only when it completes with true. The
/// sign-in module implements it; the client app provides it.
abstract interface class PhoneVerificationGate {
  /// True at once when the current account has a verified phone;
  /// otherwise opens the phone verification and completes with true only
  /// after the phone is verified or the account link is confirmed, and
  /// with false when the person backs out or the link is refused.
  Future<bool> ensureVerified();
}
