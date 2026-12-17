/// The legal documents the registration shows and consents to (contract
/// `LegalDocumentType`, BRQ-01 R9, BRQ-14 S2.3).
enum LegalDocumentType {
  termsOfService,
  privacyPolicy,
  personalDataConsent,

  /// The optional marketing consent C5.
  consentC5Marketing,
}
