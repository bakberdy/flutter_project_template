import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// What the user entered in the registration (BRQ-01 S5.2–S5.4).
class RegisterUserParams extends Equatable {
  const RegisterUserParams({
    required this.c1Granted,
    required this.c5Granted,
    required this.documents,
    required this.dateOfBirth,
    required this.displayName,
    required this.interestIds,
    required this.cityId,
  });

  /// The mandatory consent C1.
  final bool c1Granted;

  /// The optional marketing consent C5.
  final bool c5Granted;

  /// The current documents the consents were shown with.
  final List<LegalDocument> documents;

  /// A calendar date; only its year, month and day are read.
  final DateTime dateOfBirth;

  /// As typed, before trimming.
  final String displayName;

  /// Chosen interests; may be empty (A16).
  final List<String> interestIds;

  final String cityId;

  @override
  List<Object?> get props => [
    c1Granted,
    c5Granted,
    documents,
    dateOfBirth,
    displayName,
    interestIds,
    cityId,
  ];
}
