// Fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/sample_documents_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/sample_settings_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/system_app_language_data_source.dart';
import 'package:client_test_support/src/client_preferences/fake_system_app_language_data_source.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:core/core.dart' show SampleWorld;
import 'package:get_it/get_it.dart';

export 'package:client_preferences/src/features/legal_documents/data/datasources/sample_documents_data_source.dart';
export 'package:client_preferences/src/features/user_preferences/data/datasources/sample_settings_data_source.dart';
export 'package:client_test_support/src/client_preferences/fake_system_app_language_data_source.dart';

/// Registers the data sources of `client_preferences` for tests:
///
/// - `SettingsDataSource` (consents, interface language) as a fresh
///   `SampleSettingsDataSource`;
/// - `LegalDocumentsDataSource` as a fresh `SampleDocumentsDataSource`;
/// - `SystemAppLanguageDataSource` (the per-app language of the operating
///   system, a platform channel) as `FakeSystemAppLanguageDataSource`.
///
/// A test delays, holds or fails their calls through the `calls` of each
/// sample and seeds them with the sample's own methods; resolve each by its
/// own type, for example `sl<SampleSettingsDataSource>()`.
///
/// `UserPreferencesLocalDataSource` and `LegalDocumentsLocalDataSource` are
/// not faked: they run on the in-memory storage the environment provides.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// instance is registered as the implementation of its contract and under its
/// own type. Do not resolve module classes here.
Future<void> registerClientPreferencesFakes(GetIt sl) async {
  final settings = SampleSettingsDataSource(sl<SampleWorld>());
  sl.registerSingleton<SampleSettingsDataSource>(settings);
  await registerFake<SettingsDataSource>(sl, settings);

  final systemLanguage = FakeSystemAppLanguageDataSource();
  sl.registerSingleton<FakeSystemAppLanguageDataSource>(systemLanguage);
  await registerFake<SystemAppLanguageDataSource>(sl, systemLanguage);

  final legalDocuments = SampleDocumentsDataSource();
  sl.registerSingleton<SampleDocumentsDataSource>(legalDocuments);
  await registerFake<LegalDocumentsDataSource>(sl, legalDocuments);
}
