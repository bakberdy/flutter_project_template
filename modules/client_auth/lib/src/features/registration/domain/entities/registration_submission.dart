import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// A checked registration ready to send (`users_register_user`).
class RegistrationSubmission extends Equatable {
  const RegistrationSubmission({
    required this.registrationToken,
    required this.c5Granted,
    required this.documents,
    required this.dateOfBirth,
    required this.displayName,
    required this.interestIds,
    required this.cityId,
  });

  /// The token of the verified identity; never logged or persisted.
  final String registrationToken;

  /// C1 is always granted; C5 when true.
  final bool c5Granted;

  /// The exact versions consented to: the C1 documents and, with C5, the
  /// marketing consent (D4).
  final List<LegalDocument> documents;

  /// A calendar date; only its year, month and day are read.
  final DateTime dateOfBirth;

  /// Trimmed, 2–40 characters.
  final String displayName;

  final List<String> interestIds;

  final String cityId;

  @override
  List<Object?> get props => [
    registrationToken,
    c5Granted,
    documents,
    dateOfBirth,
    displayName,
    interestIds,
    cityId,
  ];
}
