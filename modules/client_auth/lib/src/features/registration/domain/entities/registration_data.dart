import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:equatable/equatable.dart';

/// What the registration shows: the consents it asks for.
class RegistrationData extends Equatable {
  const RegistrationData({required this.consents});

  final List<ConsentDocument> consents;

  /// Whether every required consent is among [grantedIds].
  bool requiredGranted(Set<String> grantedIds) => consents.every(
    (consent) => !consent.isRequired || grantedIds.contains(consent.id),
  );

  @override
  List<Object?> get props => [consents];
}
