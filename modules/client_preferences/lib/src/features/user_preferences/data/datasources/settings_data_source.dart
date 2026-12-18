import 'package:client_preferences/src/features/user_preferences/data/models/consent_model.dart';

/// The user's settings that live on a server: the consents the app asks for
/// and the interface language the user chose.
///
/// An app connects its backend by implementing this interface and registering
/// the implementation in place of `SampleSettingsDataSource`. Every method
/// throws an `ApiException` of `core` (no connection, timeout, an error
/// answer with the error envelope) and nothing else for an expected failure;
/// the repository maps it to a `Failure`.
abstract interface class SettingsDataSource {
  /// Every consent the app asks for, in the order it is shown, with the
  /// current state of the signed-in user. [languageCode] (`ru`, `kk` or `en`)
  /// is the language of the titles and descriptions.
  Future<List<ConsentModel>> consents({required String languageCode});

  /// Records that the user gave or withdrew the consent [code] for the text
  /// [version] and returns the consent as stored.
  ///
  /// Throws an error answer when [code] is unknown, when the consent cannot
  /// be withdrawn, or when [version] is not the one in force.
  Future<ConsentModel> recordConsent({
    required String code,
    required String version,
    required bool granted,
    required String languageCode,
  });

  /// Tells the server which interface language the user chose; null is "the
  /// device language". The choice is also kept on the device, so a failure
  /// here only means the server does not know it yet.
  Future<void> updateInterfaceLanguage(String? languageCode);
}
