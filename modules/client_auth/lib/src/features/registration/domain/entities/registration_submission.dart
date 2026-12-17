import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// A checked registration ready to send (`users_register_user`).
class RegistrationSubmission extends Equatable {
  const RegistrationSubmission({
    required this.registrationToken,
    required this.c5Granted,
    required this.documents,
    required this.displayName,
  });

  /// The token of the verified identity; never logged or persisted.
  final String registrationToken;

  /// C1 is always granted; C5 when true.
  final bool c5Granted;

  /// The exact versions consented to: the C1 documents and, with C5, the
  /// marketing consent.
  final List<LegalDocument> documents;

  /// Trimmed, 2–40 characters.
  final String displayName;

  @override
  List<Object?> get props => [
    registrationToken,
    c5Granted,
    documents,
    displayName,
  ];
}
