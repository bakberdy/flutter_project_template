import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:injectable/injectable.dart';

/// Ticks or unticks the consent `id` of `data`; an id the documents shown do
/// not ask for changes nothing.
@lazySingleton
class UpdateRegistrationConsentsUseCase {
  RegistrationData call({
    required RegistrationData data,
    required String id,
    required bool granted,
  }) => RegistrationData(
    consents: data.consents,
    grantedIds: {
      for (final consent in data.consents)
        if (consent.id == id ? granted : data.grantedIds.contains(consent.id))
          consent.id,
    },
  );
}
