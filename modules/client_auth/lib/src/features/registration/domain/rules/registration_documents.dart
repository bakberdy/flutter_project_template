import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';

/// The documents a registration consent carries (BRQ-01 S5.2, R9; BRQ-14
/// S2.3, AC6), as the backend checks them: C1 is given with the Terms,
/// the Privacy Policy and the personal-data consent; C5, when ticked, with
/// the marketing consent (D4).
abstract final class RegistrationDocuments {
  static const c1Types = [
    LegalDocumentType.termsOfService,
    LegalDocumentType.privacyPolicy,
    LegalDocumentType.personalDataConsent,
  ];

  static const c5Types = [LegalDocumentType.consentC5Marketing];

  /// Every type the registration needs a current version of.
  static const allTypes = [...c1Types, ...c5Types];

  /// The types a registration with [c5Granted] consents to.
  static List<LegalDocumentType> requiredTypes({required bool c5Granted}) => [
    ...c1Types,
    if (c5Granted) ...c5Types,
  ];
}
