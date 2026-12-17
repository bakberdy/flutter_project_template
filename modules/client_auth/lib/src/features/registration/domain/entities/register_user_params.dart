import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// What the user entered in the registration: the consents and the name.
class RegisterUserParams extends Equatable {
  const RegisterUserParams({
    required this.c1Granted,
    required this.c5Granted,
    required this.documents,
    required this.displayName,
  });

  /// The mandatory consent C1.
  final bool c1Granted;

  /// The optional marketing consent C5.
  final bool c5Granted;

  /// The current documents the consents were shown with.
  final List<LegalDocument> documents;

  /// As typed, before trimming.
  final String displayName;

  @override
  List<Object?> get props => [c1Granted, c5Granted, documents, displayName];
}
