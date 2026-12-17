/// Why the account is being deleted (`reason` of
/// `users_request_account_deletion`, BRQ-02 S5, A7).
enum DeleteAccountReason {
  /// "Delete account" in Settings.
  userRequest,

  /// The user unticked consent C1 (personal data): withdrawing it is treated
  /// as account deletion after a confirmation (BRQ-02 A7, BRQ-01 R9).
  consentWithdrawn,
}
