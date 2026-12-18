import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:equatable/equatable.dart';

/// What the person entered in the registration: the consents and the name.
class RegisterUserParams extends Equatable {
  const RegisterUserParams({
    required this.consents,
    required this.grantedIds,
    required this.displayName,
  });

  /// The consents the registration showed.
  final List<ConsentDocument> consents;

  /// The ids of the consents that were ticked.
  final Set<String> grantedIds;

  /// As typed, before trimming.
  final String displayName;

  @override
  List<Object?> get props => [consents, grantedIds, displayName];
}
