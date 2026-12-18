import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:core/core.dart';

/// Reads and changes the consents the app asks for.
abstract interface class SettingsRepository {
  /// Every consent in the order the data source gives them, with titles and
  /// descriptions in [languageCode].
  FutureEither<List<Consent>> consents({required String languageCode});

  /// Records a consent change for the text version in [consent] and returns
  /// the consent as stored.
  FutureEither<Consent> recordConsent({
    required Consent consent,
    required bool granted,
    required String languageCode,
  });
}
