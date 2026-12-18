import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:equatable/equatable.dart';

/// A checked registration, ready to send.
class RegistrationSubmission extends Equatable {
  const RegistrationSubmission({
    required this.registrationToken,
    required this.consents,
    required this.displayName,
  });

  /// The token of the verified identity; never logged or persisted.
  final String registrationToken;

  /// The consents that were granted, with the versions shown.
  final List<ConsentDocument> consents;

  /// Trimmed, 2–40 characters.
  final String displayName;

  @override
  List<Object?> get props => [registrationToken, consents, displayName];
}
