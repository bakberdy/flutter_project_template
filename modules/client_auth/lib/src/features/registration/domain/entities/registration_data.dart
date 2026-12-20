import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:equatable/equatable.dart';

/// What the registration shows: the consents it asks for and the ones the
/// user ticked.
class RegistrationData extends Equatable {
  const RegistrationData({required this.consents, this.grantedIds = const {}});

  final List<ConsentDocument> consents;

  /// The ids of the ticked consents; all start unticked.
  final Set<String> grantedIds;

  /// Every required consent is ticked: the registration may go on.
  bool get requiredGranted => consents.every(
    (consent) => !consent.isRequired || grantedIds.contains(consent.id),
  );

  @override
  List<Object?> get props => [consents, grantedIds];
}
