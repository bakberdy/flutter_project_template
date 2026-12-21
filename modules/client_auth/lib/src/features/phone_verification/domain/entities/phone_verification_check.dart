/// What an action that needs a verified phone finds out before it goes on.
enum PhoneVerificationCheck {
  /// The account has a verified phone: the action goes on.
  verified,

  /// Nobody is signed in: the sign-in wall comes first, not the verification.
  signedOut,

  /// The account has no verified phone: the verification flow opens.
  flowRequired,

  /// The flow closed without verifying the phone.
  declined,
}
