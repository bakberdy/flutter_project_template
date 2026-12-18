/// Why the account is being deleted (sent with the deletion request).
enum DeleteAccountReason {
  /// "Delete account" in Settings.
  userRequest,

  /// The user unticked consent C1 (personal data): withdrawing it is treated
  /// as account deletion after a confirmation.
  consentWithdrawn,
}
